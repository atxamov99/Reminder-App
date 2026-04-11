import { useState, useEffect, useRef } from 'react';
import { Plus, Search, X } from 'lucide-react';
import useReminderStore from '../store/reminderStore';
import ReminderList from '../components/reminder/ReminderList';
import ReminderModal from '../components/reminder/ReminderModal';
import StatsGrid from '../components/stats/StatsGrid';
import toast from 'react-hot-toast';

const FILTERS = [
  { key: 'all', label: 'Barchasi' },
  { key: 'active', label: 'Kutilmoqda' },
  { key: 'completed', label: 'Bajarilgan' },
  { key: 'archived', label: 'Arxiv' },
];

export default function Home() {
  const {
    reminders, loading, filter, search,
    setFilter, setSearch, fetchReminders, toggleComplete, removeReminder,
  } = useReminderStore();

  const [modalOpen, setModalOpen] = useState(false);
  const [editData, setEditData] = useState(null);
  const [deleteConfirm, setDeleteConfirm] = useState(null);
  const pollingRef = useRef(null);

  useEffect(() => {
    fetchReminders();
    pollingRef.current = setInterval(fetchReminders, 30000);
    return () => clearInterval(pollingRef.current);
  }, [filter, search]);

  const handleEdit = (reminder) => {
    setEditData(reminder);
    setModalOpen(true);
  };

  const handleDelete = async (id) => {
    try {
      await removeReminder(id);
      toast.success("Eslatma o'chirildi");
      setDeleteConfirm(null);
    } catch {
      toast.error('Xatolik yuz berdi');
    }
  };

  const handleToggle = async (id, isCompleted) => {
    try {
      await toggleComplete(id, isCompleted);
    } catch {
      toast.error('Xatolik yuz berdi');
    }
  };

  const handleModalClose = () => {
    setModalOpen(false);
    setEditData(null);
    fetchReminders();
  };

  return (
    <div className="max-w-4xl mx-auto px-4 py-6 pb-24 md:pb-8">
      <div className="mb-6">
        <h1 className="text-2xl font-bold text-gray-900 dark:text-white mb-1">Eslatmalar</h1>
        <p className="text-sm text-gray-500 dark:text-gray-400">Barcha eslatmalaringiz bir joyda</p>
      </div>

      <div className="mb-5">
        <StatsGrid reminders={reminders} />
      </div>

      <div className="flex gap-2 mb-4">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-gray-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Qidirish..."
            className="w-full pl-9 pr-9 py-2.5 text-sm rounded-xl border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-900 text-gray-900 dark:text-white placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-indigo-500/50 focus:border-indigo-400 transition-colors"
          />
          {search && (
            <button onClick={() => setSearch('')} className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600">
              <X className="w-4 h-4" />
            </button>
          )}
        </div>
        <button
          onClick={() => setModalOpen(true)}
          className="flex items-center gap-2 px-4 py-2.5 bg-indigo-500 hover:bg-indigo-600 text-white text-sm font-medium rounded-xl transition-colors shadow-sm shadow-indigo-200 dark:shadow-none"
        >
          <Plus className="w-4 h-4" />
          <span className="hidden sm:block">Yangi</span>
        </button>
      </div>

      <div className="flex gap-1.5 mb-5 overflow-x-auto scrollbar-hide">
        {FILTERS.map(({ key, label }) => (
          <button
            key={key}
            onClick={() => setFilter(key)}
            className={`px-3 py-1.5 rounded-lg text-xs font-medium whitespace-nowrap transition-colors ${
              filter === key
                ? 'bg-indigo-500 text-white'
                : 'bg-gray-100 dark:bg-gray-800 text-gray-600 dark:text-gray-400 hover:bg-gray-200 dark:hover:bg-gray-700'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      <ReminderList
        reminders={reminders}
        loading={loading}
        onToggle={handleToggle}
        onEdit={handleEdit}
        onDelete={(id) => setDeleteConfirm(id)}
      />

      {deleteConfirm && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <div className="absolute inset-0 bg-black/50 backdrop-blur-sm" onClick={() => setDeleteConfirm(null)} />
          <div className="relative bg-white dark:bg-gray-900 rounded-2xl p-6 max-w-sm w-full border border-gray-200 dark:border-gray-800 shadow-xl">
            <h3 className="font-semibold text-gray-900 dark:text-white mb-2">O'chirishni tasdiqlang</h3>
            <p className="text-sm text-gray-500 dark:text-gray-400 mb-5">Bu eslatma butunlay o'chiriladi.</p>
            <div className="flex gap-2">
              <button
                onClick={() => setDeleteConfirm(null)}
                className="flex-1 py-2.5 rounded-xl border border-gray-200 dark:border-gray-700 text-sm font-medium text-gray-600 dark:text-gray-400 hover:bg-gray-50 dark:hover:bg-gray-800 transition-colors"
              >
                Bekor
              </button>
              <button
                onClick={() => handleDelete(deleteConfirm)}
                className="flex-1 py-2.5 rounded-xl bg-red-500 hover:bg-red-600 text-white text-sm font-medium transition-colors"
              >
                O'chirish
              </button>
            </div>
          </div>
        </div>
      )}

      <ReminderModal
        isOpen={modalOpen}
        onClose={handleModalClose}
        editData={editData}
      />
    </div>
  );
}
