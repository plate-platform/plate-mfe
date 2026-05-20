import { defineAsyncComponent, defineComponent, h } from 'vue'

type ExtensionLoader = () => Promise<{ default: any }>

// The registry lives on globalThis, not in module scope. Under Module
// Federation each MFE bundles its own copy of @plate/shell-sdk, so a
// module-scoped Map would give the slot host and the extension provider
// two disconnected registries. A realm-global Map is the single source
// of truth every bundled copy shares.
const g = globalThis as Record<string, unknown>
const registry: Map<string, ExtensionLoader[]> =
  (g.__PLATE_EXT_REGISTRY__ as Map<string, ExtensionLoader[]>) ??
  (g.__PLATE_EXT_REGISTRY__ = new Map<string, ExtensionLoader[]>())

export function registerExtension(slot: string, loader: ExtensionLoader): void {
  if (!registry.has(slot)) registry.set(slot, [])
  registry.get(slot)!.push(loader)
}

export const ExtensionSlot = defineComponent({
  name: 'ExtensionSlot',
  props: {
    name: { type: String, required: true },
    context: { type: Object, default: () => ({}) },
  },
  setup(props) {
    const loaders = registry.get(props.name) ?? []
    const components = loaders.map(loader => defineAsyncComponent(loader))
    return () => components.map(c => h(c, { context: props.context }))
  },
})
