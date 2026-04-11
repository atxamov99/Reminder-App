import { useState } from 'react';
import { Music } from 'lucide-react';
import { formatForInput } from '../../utils/formatDate';
import SoundPicker from '../ui/SoundPicker';

const categories = [
  { value: 'work', label: 'Ish' },
  { value: 'workout', label: 'Trening' },
  { value: 'study', label: "O'qish" },
  { value: 'home', label: 'Uy' },
  { value: 'other', label: 'Umumiy' },
];

const priorities = [
  { value: 'low', label: 'Past' },
  { value: 'medium', label: "O'rta" },
  { value: 'high', label: 'Yuqori' },
];

const recurrences = [
  { value: 'none', label: 'Bir marta' },
  { value: 'daily', label: 'Har kun' },
  { value: 'weekly', label: 'Har hafta' },
];

const defaultForm = {
  title: '',
  message: '',
  remindAt: '',
  category: 'other',
  priority: 'medium',
  recurrence: { frequency: 'none' },
  soundId: 'bell',
  soundName: "Qo'ng'iroq",
  soundIcon: '🔔',
};

export default function ReminderForm({ initialData, onSubmit, onClose, loading }) {
  const [soundPickerOpen, setSoundPickerOpen] = useState(false);
  const [form, setForm] = useState(() => {
    if (initialData) {
      return {
        title: initialData.title || '',
        message: initialData.message || '',
        remindAt: formatForInput(initialData.remindAt) || '',
        category: initialData.category || 'other',
        priority: initialData.priority || 'medium',
        recurrence: initialData.recurrence || { frequency: 'none' },
        soundId: initialData.soundId || 'bell',
        soundName: initialData.soundName || "Qo'ng'iroq",
        soundIcon: initialData.soundIcon || '🔔',
      };
    }
    return defaultForm;
  });

  const set = (key, val) => setForm((f) => ({ ...f, [key]: val }));

  const handleSoundSelect = (sound) => {
    setForm((f) => ({
      ...f,
      soundId: sound.id,
      soundName: sound.name,
      soundIcon: sound.icon || '🎵',
    }));
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!form.title.trim()) return;
    const data = {
      ...form,
      remindAt: form.remindAt ? new Date(form.remindAt).toISOString() : undefined,
    };
    onSubmit(data);
  };

  const inputCls = 'w-full px-3 py-2 text-sm rounded-xl border border-gray-200 dark:border-gray-700 bg-gray-50 dark:bg-gray-800 text-gray-900 dark:text-white placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-indigo-500/50 focus:border-indigo-400 transition-colors';
  const labelCls = 'block text-xs font-medium text-gray-600 dark:text-gray-400 mb-1';

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div>
        <label className={labelCls}>Sarlavha *</label>
        <input
          type="text"
          value={form.title}
          onChange={(e) => set('title', e.target.value)}
          placeholder="Eslatma sarlavhasi..."
          required
          className={inputCls}
        />
      </div>

      <div>
        <label className={labelCls}>Tavsif</label>
        <textarea
          value={form.message}
          onChange={(e) => set('message', e.target.value)}
          placeholder="Qo'shimcha izoh..."
          rows={2}
          className={inputCls + ' resize-none'}
        />
      </div>

      <div>
        <label className={labelCls}>Sana va vaqt</label>
        <input
          type="datetime-local"
          value={form.remindAt}
          onChange={(e) => set('remindAt', e.target.value)}
          className={inputCls}
        />
      </div>

      <div className="grid grid-cols-2 gap-3">
        <div>
          <label className={labelCls}>Kategoriya</label>
          <select
            value={form.category}
            onChange={(e) => set('category', e.target.value)}
            className={inputCls}
          >
            {categories.map((c) => (
              <option key={c.value} value={c.value}>{c.label}</option>
            ))}
          </select>
        </div>
        <div>
          <label className={labelCls}>Muhimlik</label>
          <select
            value={form.priority}
            onChange={(e) => set('priority', e.target.value)}
            className={inputCls}
          >
            {priorities.map((p) => (
              <option key={p.value} value={p.value}>{p.label}</option>
            ))}
          </select>
        </div>
      </div>

      <div>
        <label className={labelCls}>Takrorlanish</label>
        <div className="flex gap-2">
          {recurrences.map((r) => (
            <button
              key={r.value}
              type="button"
              onClick={() => set('recurrence', { frequency: r.value })}
              className={`flex-1 py-2 rounded-xl text-xs font-medium border transition-colors ${
                form.recurrence.frequency === r.value
                  ? 'bg-indigo-500 border-indigo-500 text-white'
                  : 'border-gray-200 dark:border-gray-700 text-gray-600 dark:text-gray-400 hover:border-indigo-300'
              }`}
            >
              {r.label}
            </button>
          ))}
        </div>
      </div>

      {/* Ovoz tanlash */}
      <div>
        <label className={labelCls}>Ovoz</label>
        <button
          type="button"
          onClick={() => setSoundPickerOpen(true)}
          className="w-full flex items-center gap-3 px-3 py-2.5 rounded-xl border border-gray-200 dark:border-gray-700 bg-gray-50 dark:bg-gray-800 hover:border-indigo-400 hover:bg-indigo-50 dark:hover:bg-indigo-950 transition-colors text-left"
        >
          <span className="text-xl w-7 text-center select-none">{form.soundIcon}</span>
          <span className="flex-1 text-sm text-gray-800 dark:text-gray-200">{form.soundName}</span>
          <Music className="w-4 h-4 text-gray-400" />
        </button>
      </div>

      <div className="flex gap-2 pt-2">
        <button
          type="button"
          onClick={onClose}
          className="flex-1 py-2.5 rounded-xl border border-gray-200 dark:border-gray-700 text-sm font-medium text-gray-600 dark:text-gray-400 hover:bg-gray-50 dark:hover:bg-gray-800 transition-colors"
        >
          Bekor
        </button>
        <button
          type="submit"
          disabled={loading}
          className="flex-1 py-2.5 rounded-xl bg-indigo-500 hover:bg-indigo-600 disabled:opacity-60 text-white text-sm font-medium transition-colors"
        >
          {loading ? 'Saqlanmoqda...' : initialData ? 'Saqlash' : "Qo'shish"}
        </button>
      </div>

      <SoundPicker
        isOpen={soundPickerOpen}
        onClose={() => setSoundPickerOpen(false)}
        selectedId={form.soundId}
        onSelect={handleSoundSelect}
      />
    </form>
  );
}
