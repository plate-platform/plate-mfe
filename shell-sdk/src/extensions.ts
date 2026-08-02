import { defineAsyncComponent, defineComponent, h, ref, watch } from 'vue'

type ExtensionLoader = () => Promise<{ default: any }>

// Registry lives on the shell window (parent)
// In iframes: we'll fetch extensions via postMessage
const getRegistry = (): Map<string, ExtensionLoader[]> => {
  const win = (typeof window !== 'undefined' && window.self === window.top) ? window : globalThis
  const key = '__PLATE_EXT_REGISTRY__'
  if (!(key in win)) {
    ;(win as any)[key] = new Map<string, ExtensionLoader[]>()
  }
  return (win as any)[key]
}

// For cross-origin iframes: request extensions from parent via postMessage
const requestExtensionsFromParent = async (slotName: string): Promise<ExtensionLoader[]> => {
  if (typeof window === 'undefined' || window.self === window.top) {
    return [] // Not in an iframe
  }

  return new Promise((resolve) => {
    const messageId = Math.random().toString(36)
    const timeout = setTimeout(() => resolve([]), 2000) // 2s timeout

    const handler = (event: MessageEvent) => {
      if (event.data?.type === 'plate:extension-response' && event.data?.messageId === messageId) {
        clearTimeout(timeout)
        window.removeEventListener('message', handler)
        resolve(event.data.loaders || [])
      }
    }

    window.addEventListener('message', handler)
    window.parent.postMessage({
      type: 'plate:request-extensions',
      slotName,
      messageId
    }, '*')
  })
}

// Track changes to the registry (per-bundle instance)
const registryVersion = ref(0)

export function registerExtension(slot: string, loader: ExtensionLoader): void {
  const registry = getRegistry()
  if (!registry.has(slot)) registry.set(slot, [])
  registry.get(slot)!.push(loader)
  // Increment version to trigger reactivity
  registryVersion.value++
  console.log(`[ExtensionSlot] Registered extension for "${slot}" (v${registryVersion.value})`)

  // Notify iframes that extensions changed
  if (typeof window !== 'undefined' && window.self === window.top) {
    // Broadcast to all iframes
    const frames = window.frames as any
    for (let i = 0; i < frames.length; i++) {
      try {
        frames[i].postMessage({ type: 'plate:extensions-changed' }, '*')
      } catch (e) {
        // Ignore cross-origin errors
      }
    }
  }
}

export const ExtensionSlot = defineComponent({
  name: 'ExtensionSlot',
  props: {
    name: { type: String, required: true },
    context: { type: Object, default: () => ({}) },
  },
  setup(props) {
    const version = ref(0)
    const loaders = ref<ExtensionLoader[]>([])

    const updateLoaders = async () => {
      try {
        // Try local registry first
        const registry = getRegistry()
        let foundLoaders = registry.get(props.name) ?? []

        // If in iframe and no loaders found locally, request from parent
        if (foundLoaders.length === 0 && typeof window !== 'undefined' && window.self !== window.top) {
          const parentLoaders = await requestExtensionsFromParent(props.name)
          foundLoaders = parentLoaders
        }

        loaders.value = foundLoaders
        console.log(`[ExtensionSlot "${props.name}"] Found ${foundLoaders.length} loader(s)`)
      } catch (e) {
        console.error(`[ExtensionSlot "${props.name}"] Error loading extensions:`, e)
      }
    }

    watch(() => registryVersion.value, () => {
      updateLoaders()
    })

    // Listen for parent notifications
    if (typeof window !== 'undefined') {
      const messageHandler = (event: MessageEvent) => {
        if (event.data?.type === 'plate:extensions-changed') {
          updateLoaders()
        }
      }
      window.addEventListener('message', messageHandler)
    }

    updateLoaders()

    return () => {
      const components = loaders.value.map(loader => defineAsyncComponent(loader))
      return components.map(c => h(c, { context: props.context }))
    }
  },
})

// In shell: respond to iframe requests for extensions
if (typeof window !== 'undefined' && window.self === window.top) {
  window.addEventListener('message', (event) => {
    if (event.data?.type === 'plate:request-extensions') {
      const registry = getRegistry()
      const slotLoaders = registry.get(event.data.slotName) ?? []

      // Note: we can't serialize function objects, so send empty array
      // The iframe will need to re-request after the component loads
      event.source?.postMessage({
        type: 'plate:extension-response',
        messageId: event.data.messageId,
        loaders: []
      }, event.origin)
    }
  })
}
