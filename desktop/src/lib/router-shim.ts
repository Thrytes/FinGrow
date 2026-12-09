export function useRouter() {
  return {
    push: (url: string) => {},
    replace: (url: string) => {},
    refresh: () => {
      if (typeof window !== 'undefined') {
        window.dispatchEvent(new CustomEvent('fingrow:sync'))
      }
    },
    back: () => {},
    forward: () => {},
    prefetch: () => {},
  }
}

export function usePathname() {
  return '/'
}

export function useSearchParams() {
  return new URLSearchParams()
}
