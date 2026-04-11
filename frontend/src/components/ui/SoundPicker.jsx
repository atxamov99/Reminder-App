import { useState, useRef, useEffect } from 'react';
import { X, Play, Square, Trash2, Plus, Volume2, VolumeX } from 'lucide-react';
import {
  SOUNDS,
  previewSound,
  stopPreview,
  getCustomSounds,
  removeCustomSound,
  addFileSound,
} from '../../services/soundService';

const TABS = ['Standart', 'Mening'];

export default function SoundPicker({ isOpen, onClose, selectedId, onSelect }) {
  const [tab, setTab] = useState(0);
  const [playingId, setPlayingId] = useState(null);
  const [customSounds, setCustomSounds] = useState([]);
  const [localSelected, setLocalSelected] = useState(selectedId || 'bell');
  const fileRef = useRef();
  const timerRef = useRef();

  useEffect(() => {
    if (isOpen) {
      setLocalSelected(selectedId || 'bell');
      setCustomSounds(getCustomSounds());
    }
  }, [isOpen, selectedId]);

  useEffect(() => {
    return () => {
      stopPreview();
      clearTimeout(timerRef.current);
    };
  }, []);

  const togglePlay = (id, customUrl = null) => {
    if (playingId === id) {
      stopPreview();
      setPlayingId(null);
      clearTimeout(timerRef.current);
    } else {
      stopPreview();
      clearTimeout(timerRef.current);
      setPlayingId(id);
      previewSound(id, customUrl);
      timerRef.current = setTimeout(() => setPlayingId(null), 8000);
    }
  };

  const handleFileUpload = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    try {
      const sound = await addFileSound(file);
      setCustomSounds(getCustomSounds());
      setLocalSelected(sound.id);
    } catch (err) {
      alert(err.message);
    }
    e.target.value = '';
  };

  const handleDelete = (id) => {
    if (playingId === id) { stopPreview(); setPlayingId(null); }
    removeCustomSound(id);
    setCustomSounds(getCustomSounds());
    if (localSelected === id) setLocalSelected('bell');
  };

  const handleSave = () => {
    const allSounds = [
      ...SOUNDS,
      ...customSounds.map((s) => ({ ...s, type: 'custom' })),
    ];
    const found = allSounds.find((s) => s.id === localSelected) || SOUNDS[0];
    onSelect(found);
    stopPreview();
    setPlayingId(null);
    onClose();
  };

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center p-4">
      <div className="absolute inset-0 bg-black/50 backdrop-blur-sm" onClick={() => { stopPreview(); onClose(); }} />

      <div className="relative w-full max-w-md bg-white dark:bg-gray-900 rounded-2xl border border-gray-200 dark:border-gray-800 shadow-2xl overflow-hidden flex flex-col max-h-[80vh]">
        {/* Header */}
        <div className="flex items-center justify-between px-5 pt-5 pb-3">
          <div>
            <h2 className="font-semibold text-gray-900 dark:text-white">Ovoz tanlang</h2>
            {playingId && (
              <span className="flex items-center gap-1 text-xs text-indigo-500 mt-0.5">
                <Volume2 className="w-3 h-3" /> Ijro etilmoqda...
              </span>
            )}
          </div>
          <button
            onClick={() => { stopPreview(); onClose(); }}
            className="w-8 h-8 flex items-center justify-center rounded-lg text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-800 transition-colors"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        {/* Tabs */}
        <div className="px-5 mb-3">
          <div className="flex gap-1 p-1 bg-gray-100 dark:bg-gray-800 rounded-xl">
            {TABS.map((t, i) => (
              <button
                key={t}
                onClick={() => setTab(i)}
                className={`flex-1 py-1.5 rounded-lg text-xs font-medium transition-colors ${
                  tab === i
                    ? 'bg-white dark:bg-gray-700 text-gray-900 dark:text-white shadow-sm'
                    : 'text-gray-500 dark:text-gray-400'
                }`}
              >
                {t}
              </button>
            ))}
          </div>
        </div>

        {/* List */}
        <div className="flex-1 overflow-y-auto px-5 pb-3 space-y-1.5">
          {tab === 0 && SOUNDS.map((sound) => (
            <SoundRow
              key={sound.id}
              sound={sound}
              isSelected={localSelected === sound.id}
              isPlaying={playingId === sound.id}
              onSelect={() => setLocalSelected(sound.id)}
              onPlay={() => togglePlay(sound.id)}
            />
          ))}

          {tab === 1 && (
            <>
              <button
                onClick={() => fileRef.current?.click()}
                className="w-full flex items-center justify-center gap-2 py-3 rounded-xl border-2 border-dashed border-indigo-200 dark:border-indigo-800 text-indigo-500 text-sm font-medium hover:bg-indigo-50 dark:hover:bg-indigo-950 transition-colors mb-2"
              >
                <Plus className="w-4 h-4" /> Audio fayl yuklash
              </button>
              <input
                ref={fileRef}
                type="file"
                accept="audio/*"
                className="hidden"
                onChange={handleFileUpload}
              />

              {customSounds.length === 0 ? (
                <div className="flex flex-col items-center py-10 text-center">
                  <VolumeX className="w-10 h-10 text-gray-300 dark:text-gray-700 mb-3" />
                  <p className="text-sm text-gray-400">Hali ovoz qo'shilmagan</p>
                  <p className="text-xs text-gray-300 dark:text-gray-600 mt-1">Yuqoridagi tugmani bosing</p>
                </div>
              ) : (
                customSounds.map((sound) => (
                  <SoundRow
                    key={sound.id}
                    sound={sound}
                    isSelected={localSelected === sound.id}
                    isPlaying={playingId === sound.id}
                    onSelect={() => setLocalSelected(sound.id)}
                    onPlay={() => togglePlay(sound.id, sound.blobUrl)}
                    onDelete={() => handleDelete(sound.id)}
                  />
                ))
              )}
            </>
          )}
        </div>

        {/* Save button */}
        <div className="px-5 py-4 border-t border-gray-100 dark:border-gray-800">
          <button
            onClick={handleSave}
            className="w-full py-3 bg-gradient-to-r from-indigo-500 to-violet-500 hover:from-indigo-600 hover:to-violet-600 text-white text-sm font-semibold rounded-xl transition-all shadow-md shadow-indigo-200 dark:shadow-none"
          >
            Saqlash
          </button>
        </div>
      </div>
    </div>
  );
}

function SoundRow({ sound, isSelected, isPlaying, onSelect, onPlay, onDelete }) {
  return (
    <div
      onClick={onSelect}
      className={`flex items-center gap-3 px-3 py-2.5 rounded-xl cursor-pointer transition-all ${
        isSelected
          ? 'bg-indigo-50 dark:bg-indigo-950 border border-indigo-200 dark:border-indigo-800'
          : 'hover:bg-gray-50 dark:hover:bg-gray-800 border border-transparent'
      }`}
    >
      <span className="text-xl w-8 text-center select-none">{sound.icon || '🎵'}</span>
      <span className={`flex-1 text-sm font-medium truncate ${isSelected ? 'text-indigo-600 dark:text-indigo-400' : 'text-gray-800 dark:text-gray-200'}`}>
        {sound.name}
      </span>

      {onDelete && (
        <button
          onClick={(e) => { e.stopPropagation(); onDelete(); }}
          className="w-7 h-7 flex items-center justify-center rounded-lg text-gray-400 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-950 transition-colors"
        >
          <Trash2 className="w-3.5 h-3.5" />
        </button>
      )}

      {sound.id !== 'none' && (
        <button
          onClick={(e) => { e.stopPropagation(); onPlay(); }}
          className={`w-8 h-8 flex items-center justify-center rounded-full transition-colors flex-shrink-0 ${
            isPlaying
              ? 'bg-indigo-500 text-white'
              : 'bg-indigo-100 dark:bg-indigo-900 text-indigo-500'
          }`}
        >
          {isPlaying ? <Square className="w-3 h-3 fill-current" /> : <Play className="w-3.5 h-3.5 fill-current" />}
        </button>
      )}

      {isSelected && (
        <div className="w-2 h-2 rounded-full bg-indigo-500 flex-shrink-0" />
      )}
    </div>
  );
}
