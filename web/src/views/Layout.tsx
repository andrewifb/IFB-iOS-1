import { NavLink, Outlet } from 'react-router-dom'

export default function Layout() {
  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `flex flex-col items-center justify-center py-2 px-4 text-sm font-medium ${
      isActive ? 'text-purple-600' : 'text-gray-500 hover:text-gray-700'
    }`

  return (
    <div className="min-h-screen flex flex-col bg-gray-50">
      <main className="flex-1 overflow-auto pb-20">
        <Outlet />
      </main>
      <nav className="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 safe-area-pb flex justify-around items-stretch">
        <NavLink to="/playlist" className={linkClass}>
          <>
            <span className="text-lg">🎵</span>
            <span>Playlist</span>
          </>
        </NavLink>
        <NavLink to="/podcast" className={linkClass}>
          <>
            <span className="text-lg">🎙️</span>
            <span>Podcast</span>
          </>
        </NavLink>
        <NavLink to="/premium" className={linkClass}>
          <>
            <span className="text-lg">⭐</span>
            <span>Premium</span>
          </>
        </NavLink>
      </nav>
    </div>
  )
}
