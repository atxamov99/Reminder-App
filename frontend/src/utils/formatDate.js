import { format, formatDistanceToNow, isPast, isToday, isTomorrow } from 'date-fns';

export const formatDateTime = (dateStr) => {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  return format(date, 'dd.MM.yyyy HH:mm');
};

export const formatRelative = (dateStr) => {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  if (isToday(date)) return `Bugun ${format(date, 'HH:mm')}`;
  if (isTomorrow(date)) return `Ertaga ${format(date, 'HH:mm')}`;
  if (isPast(date)) return `${formatDistanceToNow(date, { addSuffix: true })}`;
  return format(date, 'dd.MM.yyyy HH:mm');
};

export const isOverdue = (dateStr, isCompleted) => {
  if (!dateStr || isCompleted) return false;
  return isPast(new Date(dateStr));
};

export const formatForInput = (dateStr) => {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  return format(date, "yyyy-MM-dd'T'HH:mm");
};
