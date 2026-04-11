import useReminderStore from '../store/reminderStore';
import DonutChart from '../components/stats/DonutChart';
import PriorityBarChart from '../components/stats/BarChart';
import StatsGrid from '../components/stats/StatsGrid';
import { useEffect } from 'react';

export default function Stats() {
  const { reminders, fetchReminders } = useReminderStore();

  useEffect(() => {
    fetchReminders();
  }, []);

  const completedPercent = reminders.length
    ? Math.round((reminders.filter((r) => r.isCompleted).length / reminders.length) * 100)
    : 0;

  return (
    <div className="max-w-4xl mx-auto px-4 py-6 pb-24 md:pb-8">
      <div className="mb-6">
        <h1 className="text-2xl font-bold text-gray-900 dark:text-white mb-1">Statistika</h1>
        <p className="text-sm text-gray-500 dark:text-gray-400">Eslatmalaringiz tahlili</p>
      </div>

      <div className="mb-5">
        <StatsGrid reminders={reminders} />
      </div>

      <div className="mb-4 bg-white dark:bg-gray-900 rounded-2xl border border-gray-200 dark:border-gray-800 p-4">
        <div className="flex items-center justify-between mb-2">
          <span className="text-sm font-medium text-gray-700 dark:text-gray-300">Bajarilish foizi</span>
          <span className="text-sm font-bold text-indigo-500">{completedPercent}%</span>
        </div>
        <div className="h-2 bg-gray-100 dark:bg-gray-800 rounded-full overflow-hidden">
          <div
            className="h-full bg-gradient-to-r from-indigo-500 to-violet-500 rounded-full transition-all duration-500"
            style={{ width: `${completedPercent}%` }}
          />
        </div>
      </div>

      <div className="grid md:grid-cols-2 gap-4">
        <div className="bg-white dark:bg-gray-900 rounded-2xl border border-gray-200 dark:border-gray-800 p-4">
          <h2 className="text-sm font-semibold text-gray-700 dark:text-gray-300 mb-3">Kategoriya bo'yicha</h2>
          <DonutChart reminders={reminders} />
        </div>
        <div className="bg-white dark:bg-gray-900 rounded-2xl border border-gray-200 dark:border-gray-800 p-4">
          <h2 className="text-sm font-semibold text-gray-700 dark:text-gray-300 mb-3">Muhimlik bo'yicha</h2>
          <PriorityBarChart reminders={reminders} />
        </div>
      </div>
    </div>
  );
}
