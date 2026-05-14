import type { RouteRecordRaw } from 'vue-router'

export interface NavItem {
  label: string
  path: string
  icon?: string
  requiredFeatures?: string[]
}

export interface MfeManifest {
  name: string
  routes: RouteRecordRaw[]
  navItems?: NavItem[]
  requiredFeatures?: string[]
}

export type FeatureMap = Record<string, boolean>

export interface PlateConfig {
  APP_TITLE?: string
  AUTH_ENABLED?: boolean
  AUTH_AUTHORITY?: string
  AUTH_CLIENT_ID?: string
  AUTH_REDIRECT_URI?: string
  INFRASTRUCTURE_API_URL?: string
  FLOWS_API_URL?: string
  ASSURE_API_URL?: string
  WORKLOADS_API_URL?: string
  AI_CHAT_API_URL?: string
  MFE_REMOTES?: Record<string, { url: string; required?: boolean }>
  FEATURE_ENDPOINTS?: string[]
  ENABLE_DARK_MODE?: boolean
  [key: string]: unknown
}
