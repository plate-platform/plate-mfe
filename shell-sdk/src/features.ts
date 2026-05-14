import { ref, readonly } from 'vue'
import type { FeatureMap } from './types'

const _features = ref<FeatureMap>({})

export async function loadFeatures(endpoints: string[]): Promise<void> {
  const results = await Promise.allSettled(
    endpoints.map(url =>
      fetch(`${url.replace(/\/api\/v1$/, '')}/api/v1/features`)
        .then(r => r.json())
    )
  )
  const merged: FeatureMap = {}
  for (const result of results) {
    if (result.status === 'fulfilled') {
      const { service, features } = result.value
      for (const [k, v] of Object.entries(features ?? {})) {
        merged[`${service}.${k}`] = v as boolean
      }
    }
  }
  _features.value = merged
}

export function useFeatures() {
  return readonly(_features)
}
