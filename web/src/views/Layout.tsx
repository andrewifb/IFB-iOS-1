import { NavLink, Outlet } from 'react-router-dom'

export default function Layout() {
  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `flex flex-col items-center justify-center py-2 px-4 text-sm font-medium ${
      isActive ? 'text-purple-600' : 'text-gray-500 hover:text-gray-700'
    }`

  return (
    <div className="min-h-screen flex flex-col bg-gray-100">
      <main className="flex-1 overflow-auto pb-20 w-full max-w-lg mx-auto bg-gray-50 min-h-screen sm:shadow-lg sm:border-x sm:border-gray-200">
        <Outlet />
      </main>
      <nav className="fixed bottom-0 left-0 right-0 flex justify-center safe-area-pb z-10">
        <div className="w-full max-w-lg mx-auto bg-white border-t border-gray-200 flex justify-around items-stretch shadow-[0_-2px_10px_rgba(0,0,0,0.05)]">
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
        </div>
      </nav>
    </div>
  )
}
