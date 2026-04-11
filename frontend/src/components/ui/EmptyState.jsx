import { Bell } from 'lucide-react';

export default function EmptyState({ message = "Hali eslatma yo'q", action }) {
  return (
    <div className="flex flex-col items-center justify-center py-20 text-center">
      <div className="w-16 h-16 bg-indigo-50 dark:bg-indigo-950 rounded-2xl flex items-center justify-center mb-4">
        <Bell className="w-8 h-8 text-indigo-400" />
      </div>
      <p className="text-gray-500 dark:text-gray-400 text-sm">{message}</p>
      {action && <div className="mt-4">{action}</div>}
    </div>
  );
}
