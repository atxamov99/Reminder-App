import { create } from 'zustand';

const load = () => {
  try {
    return JSON.parse(localStorage.getItem('app_settings') || '{}');
  } catch {
    return {};
  }
};

const save = (data) => {
  localStorage.setItem('app_settings', JSON.stringify(data));
};

const defaults = {
  soundId: 'bell',
  soundName: "Qo'ng'iroq",
  soundCustomUrl: null,
  notificationsEnabled: true,
};

const useSettingsStore = create((set, get) => ({
  ...defaults,
  ...load(),

  setSound: (soundId, soundName, soundCustomUrl = null) => {
    set({ soundId, soundName, soundCustomUrl });
    save({ ...get(), soundId, soundName, soundCustomUrl });
  },

  setNotifications: (enabled) => {
    set({ notificationsEnabled: enabled });
    save({ ...get(), notificationsEnabled: enabled });
  },
}));

export default useSettingsStore;
