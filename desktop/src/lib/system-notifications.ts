

type SystemNotification = {
  title: string
  body?: string
  tag?: string
}

const shown = new Set<string>()
let permissionRequested = false

type TauriInvoke = (command: string, args?: Record<string, unknown>) => Promise<unknown>

function tauriInvoke(): TauriInvoke | null {
  if (typeof window === 'undefined') return null
  const internals = (window as unknown as Record<string, any>).__TAURI_INTERNALS__
  if (internals && typeof internals.invoke === 'function') {
    return internals.invoke.bind(internals) as TauriInvoke
  }
  return null
}

async function notifyThroughTauri(invoke: TauriInvoke, payload: SystemNotification) {
  let granted: unknown = await invoke('plugin:notification|is_permission_granted')
  if (!granted) {
    granted = await invoke('plugin:notification|request_permission')
  }
  if (granted === 'granted' || granted === true) {
    await invoke('plugin:notification|notify', {
      options: {
        title: payload.title,
        body: payload.body ?? '',
      },
    })
    return true
  }
  return false
}

export async function notifySystem(payload: SystemNotification): Promise<void> {
  if (typeof window === 'undefined') return

  const key = payload.tag ?? `${payload.title}\u0000${payload.body ?? ''}`
  if (shown.has(key)) return
  shown.add(key)
  if (shown.size > 250) shown.clear()

  try {
    const invoke = tauriInvoke()
    if (invoke) {
      try {
        if (await notifyThroughTauri(invoke, payload)) return
      } catch {

      }
    }

    if (typeof Notification === 'undefined') return
    if (Notification.permission === 'granted') {
      new Notification(payload.title, { body: payload.body ?? '', tag: payload.tag })
      return
    }
    if (Notification.permission === 'default' && !permissionRequested) {
      permissionRequested = true
      const result = await Notification.requestPermission()
      if (result === 'granted') {
        new Notification(payload.title, { body: payload.body ?? '', tag: payload.tag })
      }
    }
  } catch {

  }
}

export function isWindowInBackground(): boolean {
  if (typeof document === 'undefined') return false
  if (document.visibilityState === 'hidden') return true
  return typeof document.hasFocus === 'function' ? !document.hasFocus() : false
}
