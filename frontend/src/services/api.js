import axios from 'axios';

const api = axios.create({
  baseURL: 'https://aphotic-verbally-nikia.ngrok-free.dev',
  headers: {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  },
});

export const getReminders = (params) => api.get('/api/reminders', { params });
export const createReminder = (data) => api.post('/api/reminders', data);
export const updateReminder = (id, data) => api.patch(`/api/reminders/${id}`, data);
export const deleteReminder = (id) => api.delete(`/api/reminders/${id}`);
export const bulkAction = (data) => api.patch('/api/reminders/bulk', data);

export default api;
