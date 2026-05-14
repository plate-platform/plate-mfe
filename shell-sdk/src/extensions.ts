import { defineAsyncComponent, defineComponent, h } from 'vue'

type ExtensionLoader = () => Promise<{ default: any }>
const registry = new Map<string, ExtensionLoader[]>()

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
