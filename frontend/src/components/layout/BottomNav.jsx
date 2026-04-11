import { Home, BarChart2, Settings } from 'lucide-react';
import { Link, useLocation } from 'react-router-dom';

export default function BottomNav() {
  const location = useLocation();

  const navLinks = [
    { to: '/', icon: Home, label: 'Bosh sahifa' },
    { to: '/stats', icon: BarChart2, label: 'Statistika' },
    { to: '/settings', icon: Settings, label: 'Sozlamalar' },
  ];

  return (
    <nav className="fixed bottom-0 left-0 right-0 z-40 md:hidden bg-white/90 dark:bg-gray-950/90 backdrop-blur-md border-t border-gray-200 dark:border-gray-800">
      <div className="flex items-center justify-around h-16 px-4">
        {navLinks.map(({ to, icon: Icon, label }) => (
          <Link
            key={to}
            to={to}
            className={`flex flex-col items-center gap-1 px-4 py-1 rounded-xl transition-colors ${
              location.pathname === to
                ? 'text-indigo-600 dark:text-indigo-400'
                : 'text-gray-500 dark:text-gray-500'
            }`}
          >
            <Icon className="w-5 h-5" />
            <span className="text-xs font-medium">{label}</span>
          </Link>
        ))}
      </div>
    </nav>
  );
}
