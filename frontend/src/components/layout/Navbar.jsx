import { Bell, Sun, Moon, BarChart2, Settings, Home } from 'lucide-react';
import { Link, useLocation } from 'react-router-dom';
import useThemeStore from '../../store/themeStore';

export default function Navbar() {
  const { isDark, toggleTheme } = useThemeStore();
  const location = useLocation();

  const navLinks = [
    { to: '/', icon: Home, label: 'Bosh sahifa' },
    { to: '/stats', icon: BarChart2, label: 'Statistika' },
    { to: '/settings', icon: Settings, label: 'Sozlamalar' },
  ];

  return (
    <nav className="sticky top-0 z-40 bg-white/80 dark:bg-gray-950/80 backdrop-blur-md border-b border-gray-200 dark:border-gray-800">
      <div className="max-w-4xl mx-auto px-4 h-14 flex items-center justify-between">
        <Link to="/" className="flex items-center gap-2 font-semibold text-gray-900 dark:text-white">
          <span className="w-8 h-8 bg-gradient-to-br from-indigo-500 to-violet-600 rounded-xl flex items-center justify-center">
            <Bell className="w-4 h-4 text-white" />
          </span>
          <span className="hidden sm:block text-sm">Eslatmalar</span>
        </Link>

        <div className="hidden md:flex items-center gap-1">
          {navLinks.map(({ to, icon: Icon, label }) => (
            <Link
              key={to}
              to={to}
              className={`flex items-center gap-2 px-3 py-1.5 rounded-lg text-sm font-medium transition-colors ${
                location.pathname === to
                  ? 'bg-indigo-50 dark:bg-indigo-950 text-indigo-600 dark:text-indigo-400'
                  : 'text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-white hover:bg-gray-100 dark:hover:bg-gray-800'
              }`}
            >
              <Icon className="w-4 h-4" />
              {label}
            </Link>
          ))}
        </div>

        <button
          onClick={toggleTheme}
          className="w-8 h-8 flex items-center justify-center rounded-lg text-gray-600 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-800 transition-colors"
        >
          {isDark ? <Sun className="w-4 h-4" /> : <Moon className="w-4 h-4" />}
        </button>
      </div>
    </nav>
  );
}
