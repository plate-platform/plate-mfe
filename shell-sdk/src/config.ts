import { ref, readonly } from 'vue'
import type { PlateConfig } from './types'

const _config = ref<PlateConfig>((window as any).__PLATE_CONFIG__ ?? {})

export function usePlateConfig() {
  return readonly(_config)
}

export function getConfig(): PlateConfig {
  return (window as any).__PLATE_CONFIG__ ?? {}
}
