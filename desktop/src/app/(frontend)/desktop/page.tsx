export default function DesktopPage() {
  return (
    <iframe
      src="/desktop/index.html"
      style={{
        position: 'fixed',
        top: 0,
        left: 0,
        width: '100vw',
        height: '100vh',
        border: 'none',
        margin: 0,
        padding: 0,
        overflow: 'hidden',
        background: '#0a0f1d',
      }}
      title="FinGrow Local Desktop Workspace"
    />
  )
}
