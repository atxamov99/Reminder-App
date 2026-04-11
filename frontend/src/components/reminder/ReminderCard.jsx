import { Clock, Pencil, Trash2, AlertCircle } from 'lucide-react';
import Badge from '../ui/Badge';
import { categoryColors, categoryLabels, priorityColors, priorityLabels } from '../../utils/categoryColors';
import { formatRelative, isOverdue } from '../../utils/formatDate';

export default function ReminderCard({ reminder, onToggle, onEdit, onDelete }) {
  const { _id, title, message, remindAt, isCompleted, category, priority, recurrence } = reminder;
  const catColor = categoryColors[category] || categoryColors.other;
  const priColor = priorityColors[priority] || priorityColors.low;
  const overdue = isOverdue(remindAt, isCompleted);

  return (
    <div
      className={`group bg-white dark:bg-gray-900 rounded-2xl border transition-all duration-200 hover:shadow-md ${
        isCompleted
          ? 'border-gray-100 dark:border-gray-800 opacity-60'
          : overdue
          ? 'border-red-200 dark:border-red-900'
          : 'border-gray-200 dark:border-gray-800'
      }`}
    >
      <div className="p-4 flex items-start gap-3">
        <button
          onClick={() => onToggle(_id, !isCompleted)}
          className={`mt-0.5 w-5 h-5 rounded-full border-2 flex-shrink-0 flex items-center justify-center transition-colors ${
            isCompleted
              ? 'bg-indigo-500 border-indigo-500'
              : 'border-gray-300 dark:border-gray-600 hover:border-indigo-400'
          }`}
        >
          {isCompleted && (
            <svg className="w-3 h-3 text-white" viewBox="0 0 12 12" fill="none">
              <path d="M2 6l3 3 5-5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
            </svg>
          )}
        </button>

        <div className="flex-1 min-w-0">
          <div className="flex items-start justify-between gap-2">
            <p className={`font-medium text-sm leading-snug ${isCompleted ? 'line-through text-gray-400' : 'text-gray-900 dark:text-white'}`}>
              {title}
            </p>
            <div className="flex items-center gap-1 opacity-0 group-hover:opacity-100 transition-opacity flex-shrink-0">
              <button
                onClick={() => onEdit(reminder)}
                className="w-7 h-7 flex items-center justify-center rounded-lg text-gray-400 hover:text-indigo-600 hover:bg-indigo-50 dark:hover:bg-indigo-950 transition-colors"
              >
                <Pencil className="w-3.5 h-3.5" />
              </button>
              <button
                onClick={() => onDelete(_id)}
                className="w-7 h-7 flex items-center justify-center rounded-lg text-gray-400 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-950 transition-colors"
              >
                <Trash2 className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>

          {message && (
            <p className="text-xs text-gray-500 dark:text-gray-400 mt-0.5 truncate">{message}</p>
          )}

          <div className="flex items-center flex-wrap gap-1.5 mt-2">
            {remindAt && (
              <span className={`flex items-center gap-1 text-xs ${overdue ? 'text-red-500' : 'text-gray-500 dark:text-gray-400'}`}>
                {overdue && <AlertCircle className="w-3 h-3" />}
                <Clock className="w-3 h-3" />
                {formatRelative(remindAt)}
              </span>
            )}
            <Badge className={`${catColor.bg} ${catColor.text}`}>
              {categoryLabels[category] || category}
            </Badge>
            <Badge className={`${priColor.bg} ${priColor.text}`}>
              {priorityLabels[priority] || priority}
            </Badge>
            {recurrence?.frequency && recurrence.frequency !== 'none' && (
              <Badge className="bg-indigo-50 dark:bg-indigo-950 text-indigo-600 dark:text-indigo-400">
                {recurrence.frequency === 'daily' ? 'Har kun' : 'Har hafta'}
              </Badge>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
