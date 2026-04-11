import { create } from 'zustand';
import { getReminders, createReminder, updateReminder, deleteReminder } from '../services/api';

const useReminderStore = create((set, get) => ({
  reminders: [],
  loading: false,
  error: null,
  filter: 'all',
  search: '',
  sortBy: 'remindAt',
  sortOrder: 'asc',

  setFilter: (filter) => set({ filter }),
  setSearch: (search) => set({ search }),
  setSortBy: (sortBy) => set({ sortBy }),
  setSortOrder: (sortOrder) => set({ sortOrder }),

  fetchReminders: async () => {
    set({ loading: true, error: null });
    try {
      const { filter, search, sortBy, sortOrder } = get();
      const params = { sortBy, sortOrder };
      if (search) params.search = search;
      if (filter !== 'all') {
        if (filter === 'completed') params.status = 'completed';
        else if (filter === 'active') params.status = 'active';
        else if (filter === 'archived') params.status = 'archived';
      }
      const res = await getReminders(params);
      const data = Array.isArray(res.data) ? res.data : (res.data?.items ?? res.data?.reminders ?? []);
      set({ reminders: data, loading: false });
    } catch (err) {
      set({ error: err.message, loading: false });
    }
  },

  addReminder: async (data) => {
    const res = await createReminder(data);
    set((state) => ({ reminders: [res.data, ...state.reminders] }));
    return res.data;
  },

  editReminder: async (id, data) => {
    const res = await updateReminder(id, data);
    set((state) => ({
      reminders: state.reminders.map((r) => (r._id === id ? res.data : r)),
    }));
    return res.data;
  },

  toggleComplete: async (id, isCompleted) => {
    const res = await updateReminder(id, { isCompleted });
    set((state) => ({
      reminders: state.reminders.map((r) => (r._id === id ? res.data : r)),
    }));
  },

  removeReminder: async (id) => {
    await deleteReminder(id);
    set((state) => ({
      reminders: state.reminders.filter((r) => r._id !== id),
    }));
  },
}));

export default useReminderStore;
