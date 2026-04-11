import { CheckCircle2, Clock, AlertTriangle, Bell } from 'lucide-react';
import StatCard from '../ui/StatCard';

export default function StatsGrid({ reminders = [] }) {
  const list = Array.isArray(reminders) ? reminders : [];
  const total = list.length;
  const completed = list.filter((r) => r.isCompleted).length;
  const active = list.filter((r) => !r.isCompleted && !r.isArchived).length;
  const overdue = list.filter((r) => {
    if (r.isCompleted || !r.remindAt) return false;
    return new Date(r.remindAt) < new Date();
  }).length;

  return (
    <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
      <StatCard label="Jami" value={total} colorClass="bg-indigo-50 dark:bg-indigo-950 text-indigo-500" icon={<Bell className="w-5 h-5" />} />
      <StatCard label="Bajarilgan" value={completed} colorClass="bg-emerald-50 dark:bg-emerald-950 text-emerald-500" icon={<CheckCircle2 className="w-5 h-5" />} />
      <StatCard label="Kutilmoqda" value={active} colorClass="bg-blue-50 dark:bg-blue-950 text-blue-500" icon={<Clock className="w-5 h-5" />} />
      <StatCard label="Muddati o'tgan" value={overdue} colorClass="bg-red-50 dark:bg-red-950 text-red-500" icon={<AlertTriangle className="w-5 h-5" />} />
    </div>
  );
}
