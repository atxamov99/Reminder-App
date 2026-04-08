
require('dotenv').config();

const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const { promisify } = require('node:util');
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const app = express();
const allowedCategories = ['work', 'workout', 'study', 'home', 'other'];
const allowedPriorities = ['low', 'medium', 'high'];
const allowedThemes = ['light', 'dark', 'system'];
const allowedRecurrenceFrequencies = ['none', 'daily', 'weekly', 'monthly'];
const allowedReminderStatuses = ['active', 'completed', 'archived', 'all'];
const allowedReminderSortFields = [
  'remindAt',
  'createdAt',
  'updatedAt',
  'completedAt',
  'title',
  'priority',
  'category',
];
const allowedReminderGroupBy = ['none', 'day', 'status', 'priority', 'category'];
const MAX_REMINDERS_PAGE_SIZE = 100;
const scrypt = promisify(crypto.scrypt);
const AUTH_SECRET = process.env.AUTH_SECRET;
const TELEGRAM_BOT_TOKEN = process.env.TELEGRAM_BOT_TOKEN;
const TELEGRAM_BOT_USERNAME = String(process.env.TELEGRAM_BOT_USERNAME || '')
  .trim()
  .replace(/^@/, '');
const AVATAR_UPLOAD_DIR = path.join(__dirname, 'uploads', 'avatars');
const MAX_AVATAR_SIZE_BYTES = 5 * 1024 * 1024;

fs.mkdirSync(AVATAR_UPLOAD_DIR, { recursive: true });

const reminderSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    category: {
      type: String,
      enum: allowedCategories,
      required: true,
      default: 'other',
    },
    priority: {
      type: String,
      enum: allowedPriorities,
      required: true,
      default: 'medium',
    },
    title: {
      type: String,
      required: true,
      trim: true,
      maxlength: 120,
    },
    message: {
      type: String,
      trim: true,
      maxlength: 500,
      default: '',
    },
    remindAt: {
      type: Date,
      required: true,
    },
    isTriggered: {
      type: Boolean,
      default: false,
    },
    triggeredAt: {
      type: Date,
      default: null,
    },
    isDelivered: {
      type: Boolean,
      default: false,
    },
    deliveredAt: {
      type: Date,
      default: null,
    },
    isCompleted: {
      type: Boolean,
      default: false,
    },
    completedAt: {
      type: Date,
      default: null,
    },
    isArchived: {
      type: Boolean,
      default: false,
    },
    archivedAt: {
      type: Date,
      default: null,
    },
    recurrence: {
      frequency: {
        type: String,
        enum: allowedRecurrenceFrequencies,
        default: 'none',
      },
      daysOfWeek: {
        type: [Number],
        default: [],
      },
      time: {
        type: String,
        default: null,
      },
      interval: {
        type: Number,
        default: 1,
      },
      dayOfMonth: {
        type: Number,
        default: null,
      },
      anchorDate: {
        type: Date,
        default: null,
      },
    },
  },
  {
    timestamps: true,
  }
);

reminderSchema.index({
  user: 1,
  isArchived: 1,
  isCompleted: 1,
  isTriggered: 1,
  isDelivered: 1,
  remindAt: 1,
});

const Reminder = mongoose.model('Reminder', reminderSchema);

const userSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: true,
      trim: true,
      minlength: 2,
      maxlength: 80,
    },
    email: {
      type: String,
      required: true,
      trim: true,
      lowercase: true,
      unique: true,
      maxlength: 254,
    },
    passwordHash: {
      type: String,
      required: true,
      select: false,
    },
    passwordSalt: {
      type: String,
      required: true,
      select: false,
    },
    telegramChatId: {
      type: String,
      trim: true,
      default: null,
    },
    telegramUsername: {
      type: String,
      trim: true,
      default: null,
    },
    avatarUrl: {
      type: String,
      trim: true,
      default: null,
    },
    avatarFileName: {
      type: String,
      default: null,
    },
    theme: {
      type: String,
      enum: allowedThemes,
      default: 'system',
    },
    telegramLinkCode: {
      type: String,
      default: null,
      select: false,
    },
    telegramLinkCodeExpiresAt: {
      type: Date,
      default: null,
      select: false,
    },
  },
  {
    timestamps: true,
  }
);

const User = mongoose.model('User', userSchema);

async function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derivedKey = await scrypt(password, salt, 64);

  return {
    passwordHash: derivedKey.toString('hex'),
    passwordSalt: salt,
  };
}

async function verifyPassword(password, passwordSalt, passwordHash) {
  const derivedKey = await scrypt(password, passwordSalt, 64);
  const hashedBuffer = Buffer.from(passwordHash, 'hex');

  if (hashedBuffer.length !== derivedKey.length) {
    return false;
  }

  return crypto.timingSafeEqual(hashedBuffer, derivedKey);
}

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function isValidObjectId(value) {
  return mongoose.Types.ObjectId.isValid(value);
}

function base64UrlEncode(value) {
  return Buffer.from(value)
    .toString('base64')
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/g, '');
}

function base64UrlDecode(value) {
  const normalized = value.replace(/-/g, '+').replace(/_/g, '/');
  const padding = '='.repeat((4 - (normalized.length % 4 || 4)) % 4);
  return Buffer.from(`${normalized}${padding}`, 'base64').toString('utf8');
}

function createAuthToken(userId) {
  const header = base64UrlEncode(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = base64UrlEncode(
    JSON.stringify({
      sub: String(userId),
      exp: Date.now() + 1000 * 60 * 60 * 24 * 7,
    })
  );
  const signature = crypto
    .createHmac('sha256', AUTH_SECRET)
    .update(`${header}.${payload}`)
    .digest('base64')
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/g, '');

  return `${header}.${payload}.${signature}`;
}

function verifyAuthToken(token) {
  const parts = token.split('.');
  if (parts.length !== 3) {
    throw new Error('Token structure is invalid.');
  }

  const [header, payload, signature] = parts;
  const expectedSignature = crypto
    .createHmac('sha256', AUTH_SECRET)
    .update(`${header}.${payload}`)
    .digest();
  const providedSignature = Buffer.from(
    signature.replace(/-/g, '+').replace(/_/g, '/'),
    'base64'
  );

  if (providedSignature.length !== expectedSignature.length) {
    throw new Error('Token signature is invalid.');
  }

  if (!crypto.timingSafeEqual(providedSignature, expectedSignature)) {
    throw new Error('Token signature is invalid.');
  }

  const parsedPayload = JSON.parse(base64UrlDecode(payload));
  if (!parsedPayload.sub || !isValidObjectId(parsedPayload.sub)) {
    throw new Error('Token subject is invalid.');
  }

  if (!parsedPayload.exp || Number(parsedPayload.exp) <= Date.now()) {
    throw new Error('Token expired.');
  }

  return {
    userId: parsedPayload.sub,
  };
}

function serializeUser(user) {
  return {
    id: user._id,
    name: user.name,
    email: user.email,
    telegramChatId: user.telegramChatId,
    telegramUsername: user.telegramUsername,
    avatarUrl: user.avatarUrl,
    theme: user.theme,
    createdAt: user.createdAt,
  };
}

function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function isValidTelegramChatId(value) {
  return /^-?\d+$/.test(String(value).trim());
}

function isValidTelegramUsername(value) {
  return /^@?[A-Za-z0-9_]{5,32}$/.test(String(value).trim());
}

function parseRecurrenceTime(value) {
  const normalizedValue = String(value || '').trim();
  const match = /^([01]?\d|2[0-3]):([0-5]\d)$/.exec(normalizedValue);

  if (!match) {
    return null;
  }

  return {
    time: `${match[1].padStart(2, '0')}:${match[2]}`,
    hours: Number(match[1]),
    minutes: Number(match[2]),
  };
}

function normalizeRecurrenceInterval(value) {
  if (value === undefined || value === null || value === '') {
    return 1;
  }

  const normalizedValue = Number.parseInt(String(value), 10);
  if (!Number.isInteger(normalizedValue) || normalizedValue < 1 || normalizedValue > 365) {
    throw new Error('Recurrence interval is invalid.');
  }

  return normalizedValue;
}

function normalizeRecurrenceDayOfMonth(value, fallbackDate) {
  if (value === undefined || value === null || value === '') {
    return fallbackDate.getDate();
  }

  const normalizedValue = Number.parseInt(String(value), 10);
  if (!Number.isInteger(normalizedValue) || normalizedValue < 1 || normalizedValue > 31) {
    throw new Error('Recurrence dayOfMonth is invalid.');
  }

  return normalizedValue;
}

function getLastDayOfMonth(year, monthIndex) {
  return new Date(year, monthIndex + 1, 0).getDate();
}

function setDateToDayOfMonth(date, dayOfMonth) {
  const adjustedDate = new Date(date);
  adjustedDate.setDate(1);
  adjustedDate.setDate(
    Math.min(dayOfMonth, getLastDayOfMonth(adjustedDate.getFullYear(), adjustedDate.getMonth()))
  );
  return adjustedDate;
}

function startOfWeek(date) {
  const normalizedDate = new Date(date);
  normalizedDate.setHours(0, 0, 0, 0);
  normalizedDate.setDate(normalizedDate.getDate() - normalizedDate.getDay());
  return normalizedDate;
}

function getWeeksDifference(leftDate, rightDate) {
  const millisecondsInWeek = 7 * 24 * 60 * 60 * 1000;
  return Math.floor((startOfWeek(leftDate).getTime() - startOfWeek(rightDate).getTime()) / millisecondsInWeek);
}

function getMonthsDifference(leftDate, rightDate) {
  return (
    (leftDate.getFullYear() - rightDate.getFullYear()) * 12 +
    (leftDate.getMonth() - rightDate.getMonth())
  );
}

function normalizeReminderStatus(value) {
  if (value === undefined) {
    return 'active';
  }

  const normalizedValue = String(value).trim().toLowerCase();
  if (!allowedReminderStatuses.includes(normalizedValue)) {
    throw new Error('Reminder status is invalid.');
  }

  return normalizedValue;
}

function normalizeReminderSortField(value) {
  if (value === undefined) {
    return 'remindAt';
  }

  const normalizedValue = String(value).trim();
  if (!allowedReminderSortFields.includes(normalizedValue)) {
    throw new Error('Reminder sort field is invalid.');
  }

  return normalizedValue;
}

function normalizeSortOrder(value) {
  if (value === undefined) {
    return 'asc';
  }

  const normalizedValue = String(value).trim().toLowerCase();
  if (!['asc', 'desc'].includes(normalizedValue)) {
    throw new Error('Reminder sort order is invalid.');
  }

  return normalizedValue;
}

function normalizeReminderGroupBy(value) {
  if (value === undefined) {
    return 'none';
  }

  const normalizedValue = String(value).trim().toLowerCase();
  if (!allowedReminderGroupBy.includes(normalizedValue)) {
    throw new Error('Reminder groupBy is invalid.');
  }

  return normalizedValue;
}

function normalizePositiveInteger(value, fieldName, { min = 1, max = Number.MAX_SAFE_INTEGER } = {}) {
  if (value === undefined) {
    return null;
  }

  const parsedValue = Number.parseInt(String(value), 10);
  if (!Number.isInteger(parsedValue) || parsedValue < min || parsedValue > max) {
    throw new Error(`${fieldName} is invalid.`);
  }

  return parsedValue;
}

function buildReminderStatusFilter(status) {
  if (status === 'all') {
    return {};
  }

  if (status === 'archived') {
    return { isArchived: true };
  }

  if (status === 'completed') {
    return {
      isArchived: false,
      isCompleted: true,
    };
  }

  return {
    isArchived: false,
    isCompleted: false,
  };
}

function buildReminderSort(sortBy, sortOrder) {
  const direction = sortOrder === 'desc' ? -1 : 1;

  if (sortBy === 'priority') {
    return {
      priority: direction,
      remindAt: 1,
      createdAt: 1,
    };
  }

  return {
    [sortBy]: direction,
    createdAt: 1,
    _id: 1,
  };
}

function getReminderStatusLabel(reminder) {
  if (reminder.isArchived) {
    return 'archived';
  }

  if (reminder.isCompleted) {
    return 'completed';
  }

  return 'active';
}

function getReminderGroupKey(reminder, groupBy) {
  if (groupBy === 'day') {
    const date = new Date(reminder.remindAt);
    if (Number.isNaN(date.getTime())) {
      return 'unknown';
    }

    return date.toISOString().slice(0, 10);
  }

  if (groupBy === 'status') {
    return getReminderStatusLabel(reminder);
  }

  if (groupBy === 'priority') {
    return reminder.priority || 'unknown';
  }

  if (groupBy === 'category') {
    return reminder.category || 'unknown';
  }

  return null;
}

function buildReminderGroups(reminders, groupBy) {
  if (groupBy === 'none') {
    return null;
  }

  const groupsMap = new Map();

  for (const reminder of reminders) {
    const key = getReminderGroupKey(reminder, groupBy);
    if (key === null) {
      continue;
    }

    if (!groupsMap.has(key)) {
      groupsMap.set(key, []);
    }

    groupsMap.get(key).push(reminder);
  }

  return [...groupsMap.entries()].map(([key, items]) => ({
    key,
    items,
    total: items.length,
  }));
}

function shouldReturnReminderCollection(query) {
  return (
    query.page !== undefined ||
    query.limit !== undefined ||
    query.groupBy !== undefined ||
    query.status !== undefined ||
    query.sortBy !== undefined ||
    query.sortOrder !== undefined
  );
}

function normalizeRecurrenceInput(recurrence, fallbackDate) {
  if (recurrence === undefined || recurrence === null) {
    return null;
  }

  if (typeof recurrence !== 'object' || Array.isArray(recurrence)) {
    throw new Error('Recurrence is invalid.');
  }

  const frequency = recurrence.frequency ?? 'none';
  if (!allowedRecurrenceFrequencies.includes(frequency)) {
    throw new Error('Recurrence frequency is invalid.');
  }

  if (frequency === 'none') {
    return {
      frequency: 'none',
      daysOfWeek: [],
      time: null,
      interval: 1,
      dayOfMonth: null,
      anchorDate: null,
    };
  }

  const interval = normalizeRecurrenceInterval(recurrence.interval);

  const parsedTime =
    parseRecurrenceTime(recurrence.time) ||
    parseRecurrenceTime(
      `${String(fallbackDate.getHours()).padStart(2, '0')}:${String(
        fallbackDate.getMinutes()
      ).padStart(2, '0')}`
    );

  if (!parsedTime) {
    throw new Error('Recurrence time is invalid.');
  }

  if (frequency === 'daily') {
    return {
      frequency: 'daily',
      daysOfWeek: [],
      time: parsedTime.time,
      interval,
      dayOfMonth: null,
      anchorDate: new Date(fallbackDate),
    };
  }

  if (frequency === 'weekly') {
    if (!Array.isArray(recurrence.daysOfWeek) || recurrence.daysOfWeek.length === 0) {
      throw new Error('Weekly recurrence daysOfWeek is required.');
    }

    const daysOfWeek = [...new Set(recurrence.daysOfWeek.map(Number))].sort(
      (left, right) => left - right
    );

    if (daysOfWeek.some((day) => !Number.isInteger(day) || day < 0 || day > 6)) {
      throw new Error('Weekly recurrence daysOfWeek is invalid.');
    }

    return {
      frequency: 'weekly',
      daysOfWeek,
      time: parsedTime.time,
      interval,
      dayOfMonth: null,
      anchorDate: new Date(fallbackDate),
    };
  }

  const dayOfMonth = normalizeRecurrenceDayOfMonth(recurrence.dayOfMonth, fallbackDate);

  return {
    frequency: 'monthly',
    daysOfWeek: [],
    time: parsedTime.time,
    interval,
    dayOfMonth,
    anchorDate: new Date(fallbackDate),
  };
}

function getNextRecurringRemindAt(reminder, baseDate = new Date()) {
  const recurrence = reminder.recurrence || { frequency: 'none' };

  if (recurrence.frequency === 'none') {
    return null;
  }

  const parsedTime = parseRecurrenceTime(recurrence.time);
  if (!parsedTime) {
    return null;
  }

  const interval = normalizeRecurrenceInterval(recurrence.interval);
  const anchorDate = recurrence.anchorDate
    ? new Date(recurrence.anchorDate)
    : new Date(reminder.remindAt || baseDate);

  const nextDate = new Date(baseDate);
  nextDate.setSeconds(0, 0);
  nextDate.setHours(parsedTime.hours, parsedTime.minutes, 0, 0);

  if (recurrence.frequency === 'daily') {
    if (nextDate.getTime() <= baseDate.getTime()) {
      nextDate.setDate(nextDate.getDate() + interval);
    }

    return nextDate;
  }

  if (recurrence.frequency === 'weekly') {
    for (let offset = 0; offset <= 366; offset += 1) {
      const candidate = new Date(nextDate);
      candidate.setDate(nextDate.getDate() + offset);

      if (!recurrence.daysOfWeek.includes(candidate.getDay())) {
        continue;
      }

      if (candidate.getTime() <= baseDate.getTime()) {
        continue;
      }

      const weeksDifference = getWeeksDifference(candidate, anchorDate);
      if (weeksDifference < 0 || weeksDifference % interval !== 0) {
        continue;
      }

      return candidate;
    }

    return null;
  }

  const dayOfMonth = normalizeRecurrenceDayOfMonth(recurrence.dayOfMonth, anchorDate);

  for (let offset = 0; offset <= 60; offset += 1) {
    const candidate = new Date(anchorDate);
    candidate.setDate(1);
    candidate.setMonth(anchorDate.getMonth() + offset);
    candidate.setHours(parsedTime.hours, parsedTime.minutes, 0, 0);

    const normalizedCandidate = setDateToDayOfMonth(candidate, dayOfMonth);

    if (normalizedCandidate.getTime() <= baseDate.getTime()) {
      continue;
    }

    const monthsDifference = getMonthsDifference(normalizedCandidate, anchorDate);
    if (monthsDifference < 0 || monthsDifference % interval !== 0) {
      continue;
    }

    return normalizedCandidate;
  }

  return null;
}

function isValidHttpUrl(value) {
  try {
    const parsedUrl = new URL(String(value).trim());
    return parsedUrl.protocol === 'http:' || parsedUrl.protocol === 'https:';
  } catch {
    return false;
  }
}

function buildAvatarPublicUrl(req, fileName) {
  return `${req.protocol}://${req.get('host')}/uploads/avatars/${fileName}`;
}

function getTelegramBotMetadata() {
  if (!TELEGRAM_BOT_USERNAME) {
    return {
      telegramBotUsername: null,
      telegramBotUrl: null,
    };
  }

  return {
    telegramBotUsername: `@${TELEGRAM_BOT_USERNAME}`,
    telegramBotUrl: `https://t.me/${TELEGRAM_BOT_USERNAME}`,
  };
}

function buildTelegramStartUrl(linkCode) {
  if (!TELEGRAM_BOT_USERNAME || !linkCode) {
    return null;
  }

  return `https://t.me/${TELEGRAM_BOT_USERNAME}?start=${encodeURIComponent(
    String(linkCode).trim()
  )}`;
}

function extractTelegramLinkCode(text) {
  const normalizedText = String(text || '').trim();

  if (!normalizedText) {
    return null;
  }

  const startCommandMatch = /^\/start(?:@\w+)?(?:\s+(.+))?$/i.exec(normalizedText);
  if (startCommandMatch) {
    const commandPayload = String(startCommandMatch[1] || '').trim();
    return commandPayload ? commandPayload.toUpperCase() : null;
  }

  return normalizedText.toUpperCase();
}

function deleteAvatarFile(fileName) {
  if (!fileName) {
    return;
  }

  const filePath = path.join(AVATAR_UPLOAD_DIR, fileName);
  if (fs.existsSync(filePath)) {
    fs.unlinkSync(filePath);
  }
}

function saveAvatarFile({ fileName, mimeType, fileBase64 }) {
  const normalizedFileName = String(fileName || '').trim();
  const normalizedMimeType = String(mimeType || '').trim().toLowerCase();

  if (!normalizedFileName) {
    throw new Error('Avatar fileName is required.');
  }

  if (!['image/jpeg', 'image/png', 'image/webp'].includes(normalizedMimeType)) {
    throw new Error('Avatar mimeType is invalid.');
  }

  if (!fileBase64 || typeof fileBase64 !== 'string') {
    throw new Error('Avatar fileBase64 is required.');
  }

  const fileBuffer = Buffer.from(fileBase64, 'base64');
  if (!fileBuffer.length) {
    throw new Error('Avatar file is empty.');
  }

  if (fileBuffer.length > MAX_AVATAR_SIZE_BYTES) {
    throw new Error('Avatar file is too large.');
  }

  const extensionByMimeType = {
    'image/jpeg': '.jpg',
    'image/png': '.png',
    'image/webp': '.webp',
  };
  const generatedFileName = `${crypto.randomUUID()}${extensionByMimeType[normalizedMimeType]}`;
  const filePath = path.join(AVATAR_UPLOAD_DIR, generatedFileName);

  fs.writeFileSync(filePath, fileBuffer);

  return generatedFileName;
}

function formatTelegramReminderMessage(reminder) {
  const categoryLabels = {
    work: 'Работа',
    workout: 'Тренировка',
    study: 'Учеба',
    home: 'Дом',
    other: 'Другое',
  };
  const priorityLabels = {
    low: 'Низкий',
    medium: 'Средний',
    high: 'Высокий',
  };

  return [
    'Напоминание',
    `Название: ${reminder.title}`,
    `Вид: ${categoryLabels[reminder.category] || reminder.category}`,
    `Приоритет: ${priorityLabels[reminder.priority] || reminder.priority}`,
    `Время: ${new Date(reminder.remindAt).toLocaleString('ru-RU')}`,
    `Сообщение: ${reminder.message || 'Без дополнительного текста.'}`,
  ].join('\n');
}

async function sendTelegramMessage(chatId, text) {
  const response = await fetch(
    `https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage`,
    {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        chat_id: chatId,
        text,
      }),
    }
  );

  if (!response.ok) {
    const errorText = await response.text();
    throw new Error(`Telegram API error: ${errorText}`);
  }
}

let isReminderWorkerRunning = false;
let isTelegramLinkWorkerRunning = false;
let lastTelegramUpdateId = 0;

async function fetchTelegramUpdates() {
  const url = new URL(
    `https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getUpdates`
  );

  if (lastTelegramUpdateId > 0) {
    url.searchParams.set('offset', String(lastTelegramUpdateId));
  }

  url.searchParams.set('timeout', '0');

  const response = await fetch(url, {
    method: 'GET',
  });

  if (!response.ok) {
    const errorText = await response.text();
    throw new Error(`Telegram getUpdates error: ${errorText}`);
  }

  const payload = await response.json();
  if (!payload.ok || !Array.isArray(payload.result)) {
    throw new Error('Telegram getUpdates returned invalid payload.');
  }

  return payload.result;
}

async function processTelegramLinkUpdates() {
  if (isTelegramLinkWorkerRunning || !TELEGRAM_BOT_TOKEN) {
    return;
  }

  isTelegramLinkWorkerRunning = true;

  try {
    const updates = await fetchTelegramUpdates();

    for (const update of updates) {
      lastTelegramUpdateId = Math.max(lastTelegramUpdateId, update.update_id + 1);

      const text = update?.message?.text?.trim();
      const chatId = update?.message?.chat?.id;
      const telegramUsername = update?.message?.from?.username;

      if (!text || !chatId) {
        continue;
      }

      const normalizedCode = extractTelegramLinkCode(text);
      if (!normalizedCode) {
        continue;
      }

      const user = await User.findOne({
        telegramLinkCode: normalizedCode,
        telegramLinkCodeExpiresAt: { $gt: new Date() },
      }).select('+telegramLinkCode +telegramLinkCodeExpiresAt');

      if (!user) {
        continue;
      }

      user.telegramChatId = String(chatId);
      user.telegramUsername = telegramUsername ? `@${telegramUsername}` : null;
      user.telegramLinkCode = null;
      user.telegramLinkCodeExpiresAt = null;
      await user.save();

      await sendTelegramMessage(
        String(chatId),
        'Telegram успешно привязан к вашему аккаунту напоминаний.'
      );
    }
  } catch (error) {
    console.error('Telegram link worker failed:', error.message);
  } finally {
    isTelegramLinkWorkerRunning = false;
  }
}

async function processDueReminders() {
  if (isReminderWorkerRunning || !TELEGRAM_BOT_TOKEN) {
    return;
  }

  isReminderWorkerRunning = true;

  try {
    const telegramConnectedUsers = await User.find({
      telegramChatId: { $exists: true, $ne: null },
    }).select('_id');

    if (telegramConnectedUsers.length === 0) {
      return;
    }

    const dueReminders = await Reminder.find({
      user: { $in: telegramConnectedUsers.map((user) => user._id) },
      isArchived: false,
      isCompleted: false,
      isTriggered: false,
      isDelivered: false,
      remindAt: { $lte: new Date() },
    }).populate('user');

    for (const reminder of dueReminders) {
      if (!reminder.user || !reminder.user.telegramChatId) {
        continue;
      }

      try {
        await sendTelegramMessage(
          reminder.user.telegramChatId,
          formatTelegramReminderMessage(reminder)
        );

        const nextRecurringRemindAt = getNextRecurringRemindAt(
          reminder,
          new Date()
        );

        if (nextRecurringRemindAt) {
          await Reminder.updateOne(
            {
              _id: reminder._id,
              isDelivered: false,
            },
            {
              $set: {
                remindAt: nextRecurringRemindAt,
                isTriggered: false,
                triggeredAt: new Date(),
                isDelivered: false,
                deliveredAt: null,
                isCompleted: false,
                completedAt: null,
              },
            }
          );

          continue;
        }

        await Reminder.updateOne(
          {
            _id: reminder._id,
            isDelivered: false,
          },
          {
            $set: {
              isTriggered: true,
              triggeredAt: new Date(),
              isDelivered: true,
              deliveredAt: new Date(),
              isCompleted: true,
              completedAt: new Date(),
            },
          }
        );
      } catch (error) {
        console.error(
          `Telegram delivery failed for reminder ${reminder._id}:`,
          error.message
        );
      }
    }
  } catch (error) {
    console.error('Telegram reminder worker failed:', error.message);
  } finally {
    isReminderWorkerRunning = false;
  }
}

async function requireAuth(req, res, next) {
  try {
    const authorization = req.headers.authorization;

    if (!authorization || !authorization.startsWith('Bearer ')) {
      return res.status(401).json({ message: 'Authorization token is required.' });
    }

    const token = authorization.slice('Bearer '.length).trim();
    const { userId } = verifyAuthToken(token);
    const user = await User.findById(userId);

    if (!user) {
      return res.status(401).json({ message: 'User for this token not found.' });
    }

    req.user = user;
    next();
  } catch (_error) {
    res.status(401).json({ message: 'Invalid or expired authorization token.' });
  }
}

app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.get('/', (_req, res) => {
  res.json({
    name: 'Reminder API',
    status: 'ok',
  });
});

app.get('/api/reminders', requireAuth, async (req, res) => {
  try {
    const {
      search,
      priority,
      category,
      status,
      sortBy,
      sortOrder,
      page,
      limit,
      groupBy,
    } = req.query;

    const normalizedStatus = normalizeReminderStatus(status);
    const normalizedSortBy = normalizeReminderSortField(sortBy);
    const normalizedSortOrder = normalizeSortOrder(sortOrder);
    const normalizedGroupBy = normalizeReminderGroupBy(groupBy);
    const normalizedPage = normalizePositiveInteger(page, 'Reminder page');
    const normalizedLimit = normalizePositiveInteger(limit, 'Reminder limit', {
      max: MAX_REMINDERS_PAGE_SIZE,
    });

    const filters = {
      user: req.user._id,
      ...buildReminderStatusFilter(normalizedStatus),
    };

    if (priority !== undefined) {
      if (!allowedPriorities.includes(priority)) {
        return res.status(400).json({ message: 'Reminder priority is invalid.' });
      }

      filters.priority = priority;
    }

    if (category !== undefined) {
      if (!allowedCategories.includes(category)) {
        return res.status(400).json({ message: 'Reminder category is invalid.' });
      }

      filters.category = category;
    }

    if (search !== undefined && String(search).trim()) {
      filters.title = {
        $regex: escapeRegex(String(search).trim()),
        $options: 'i',
      };
    }

    const sort = buildReminderSort(normalizedSortBy, normalizedSortOrder);
    const shouldReturnCollection = shouldReturnReminderCollection(req.query);

    if (!shouldReturnCollection) {
      const reminders = await Reminder.find(filters).sort(sort);
      return res.json(reminders);
    }

    const safeLimit = normalizedLimit || 20;
    const safePage = normalizedPage || 1;
    const skip = (safePage - 1) * safeLimit;

    const [totalItems, reminders] = await Promise.all([
      Reminder.countDocuments(filters),
      Reminder.find(filters).sort(sort).skip(skip).limit(safeLimit),
    ]);

    const totalPages = totalItems === 0 ? 0 : Math.ceil(totalItems / safeLimit);

    res.json({
      items: reminders,
      pagination: {
        page: safePage,
        limit: safeLimit,
        totalItems,
        totalPages,
        hasNextPage: safePage < totalPages,
        hasPreviousPage: safePage > 1 && totalPages > 0,
      },
      filters: {
        search: search !== undefined ? String(search).trim() : '',
        priority: priority !== undefined ? priority : null,
        category: category !== undefined ? category : null,
        status: normalizedStatus,
        sortBy: normalizedSortBy,
        sortOrder: normalizedSortOrder,
        groupBy: normalizedGroupBy,
      },
      groups: buildReminderGroups(reminders, normalizedGroupBy),
    });
  } catch (error) {
    if (error instanceof Error && /is invalid\.$/.test(error.message)) {
      return res.status(400).json({ message: error.message });
    }

    res.status(500).json({ message: 'Failed to load reminders.' });
  }
});

app.post('/api/auth/register', async (req, res) => {
  try {
    const { name, email, password, confirmPassword } = req.body;

    if (!name || !String(name).trim()) {
      return res.status(400).json({ message: 'Name is required.' });
    }

    const normalizedName = String(name).trim();
    if (normalizedName.length < 2 || normalizedName.length > 80) {
      return res.status(400).json({
        message: 'Name must contain from 2 to 80 characters.',
      });
    }

    if (!email || !String(email).trim()) {
      return res.status(400).json({ message: 'Email is required.' });
    }

    const normalizedEmail = String(email).trim().toLowerCase();
    if (!isValidEmail(normalizedEmail)) {
      return res.status(400).json({ message: 'Email is invalid.' });
    }

    if (!password || typeof password !== 'string') {
      return res.status(400).json({ message: 'Password is required.' });
    }

    if (password.length < 8) {
      return res.status(400).json({
        message: 'Password must contain at least 8 characters.',
      });
    }

    if (confirmPassword !== undefined) {
      if (typeof confirmPassword !== 'string') {
        return res.status(400).json({ message: 'Password confirmation is invalid.' });
      }

      if (confirmPassword !== password) {
        return res.status(400).json({ message: 'Passwords do not match.' });
      }
    }

    const existingUser = await User.findOne({ email: normalizedEmail });
    if (existingUser) {
      return res.status(409).json({ message: 'User with this email exists.' });
    }

    const { passwordHash, passwordSalt } = await hashPassword(password);

    const user = await User.create({
      name: normalizedName,
      email: normalizedEmail,
      passwordHash,
      passwordSalt,
    });
    const token = createAuthToken(user._id);

    res.status(201).json({
      message: 'User registered.',
      token,
      user: serializeUser(user),
    });
  } catch (error) {
    if (error?.code === 11000) {
      return res.status(409).json({ message: 'User with this email exists.' });
    }

    res.status(500).json({ message: 'Failed to register user.' });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !String(email).trim()) {
      return res.status(400).json({ message: 'Email is required.' });
    }

    const normalizedEmail = String(email).trim().toLowerCase();
    if (!isValidEmail(normalizedEmail)) {
      return res.status(400).json({ message: 'Email is invalid.' });
    }

    if (!password || typeof password !== 'string') {
      return res.status(400).json({ message: 'Password is required.' });
    }

    const user = await User.findOne({ email: normalizedEmail }).select(
      '+passwordHash +passwordSalt'
    );

    if (!user) {
      return res.status(401).json({ message: 'Invalid email or password.' });
    }

    const isPasswordValid = await verifyPassword(
      password,
      user.passwordSalt,
      user.passwordHash
    );

    if (!isPasswordValid) {
      return res.status(401).json({ message: 'Invalid email or password.' });
    }
    const token = createAuthToken(user._id);

    res.json({
      message: 'Login successful.',
      token,
      user: serializeUser(user),
    });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to login.' });
  }
});

app.get('/api/auth/me', requireAuth, (req, res) => {
  res.json({
    user: serializeUser(req.user),
  });
});

app.patch('/api/auth/password', requireAuth, async (req, res) => {
  try {
    const { currentPassword, newPassword, confirmPassword } = req.body;

    if (!currentPassword || typeof currentPassword !== 'string') {
      return res.status(400).json({ message: 'Current password is required.' });
    }

    if (!newPassword || typeof newPassword !== 'string') {
      return res.status(400).json({ message: 'New password is required.' });
    }

    if (newPassword.length < 8) {
      return res.status(400).json({
        message: 'New password must contain at least 8 characters.',
      });
    }

    if (newPassword === currentPassword) {
      return res.status(400).json({
        message: 'New password must be different from current password.',
      });
    }

    if (confirmPassword !== undefined) {
      if (typeof confirmPassword !== 'string') {
        return res.status(400).json({
          message: 'Password confirmation is invalid.',
        });
      }

      if (confirmPassword !== newPassword) {
        return res.status(400).json({ message: 'Passwords do not match.' });
      }
    }

    const userWithPassword = await User.findById(req.user._id).select(
      '+passwordHash +passwordSalt'
    );

    if (!userWithPassword) {
      return res.status(404).json({ message: 'User not found.' });
    }

    const isPasswordValid = await verifyPassword(
      currentPassword,
      userWithPassword.passwordSalt,
      userWithPassword.passwordHash
    );

    if (!isPasswordValid) {
      return res.status(401).json({ message: 'Current password is invalid.' });
    }

    const { passwordHash, passwordSalt } = await hashPassword(newPassword);
    userWithPassword.passwordHash = passwordHash;
    userWithPassword.passwordSalt = passwordSalt;
    await userWithPassword.save();

    res.json({ message: 'Password updated.' });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to update password.' });
  }
});

app.patch('/api/auth/profile', requireAuth, async (req, res) => {
  try {
    const {
      name,
      email,
      telegramUsername,
      avatarUrl,
      avatarFile,
      removeAvatar,
      theme,
    } = req.body;

    if (
      name === undefined &&
      email === undefined &&
      telegramUsername === undefined &&
      avatarUrl === undefined &&
      avatarFile === undefined &&
      removeAvatar === undefined &&
      theme === undefined
    ) {
      return res.status(400).json({ message: 'No profile fields to update.' });
    }

    const userWithPassword = await User.findById(req.user._id);

    if (!userWithPassword) {
      return res.status(404).json({ message: 'User not found.' });
    }

    if (name !== undefined) {
      const normalizedName = String(name).trim();

      if (!normalizedName) {
        return res.status(400).json({ message: 'Name is required.' });
      }

      if (normalizedName.length < 2 || normalizedName.length > 80) {
        return res.status(400).json({
          message: 'Name must contain from 2 to 80 characters.',
        });
      }

      userWithPassword.name = normalizedName;
    }

    if (email !== undefined) {
      const normalizedEmail = String(email).trim().toLowerCase();

      if (!normalizedEmail) {
        return res.status(400).json({ message: 'Email is required.' });
      }

      if (!isValidEmail(normalizedEmail)) {
        return res.status(400).json({ message: 'Email is invalid.' });
      }

      const existingUser = await User.findOne({
        email: normalizedEmail,
        _id: { $ne: req.user._id },
      });

      if (existingUser) {
        return res.status(409).json({ message: 'User with this email exists.' });
      }

      userWithPassword.email = normalizedEmail;
    }

    if (telegramUsername !== undefined) {
      const normalizedTelegramUsername = String(telegramUsername).trim();

      if (!normalizedTelegramUsername) {
        userWithPassword.telegramUsername = null;
      } else {
        if (!isValidTelegramUsername(normalizedTelegramUsername)) {
          return res
            .status(400)
            .json({ message: 'Telegram username is invalid.' });
        }

        userWithPassword.telegramUsername = normalizedTelegramUsername.startsWith(
          '@'
        )
          ? normalizedTelegramUsername
          : `@${normalizedTelegramUsername}`;
      }
    }

    if (theme !== undefined) {
      if (!allowedThemes.includes(theme)) {
        return res.status(400).json({ message: 'Theme is invalid.' });
      }

      userWithPassword.theme = theme;
    }

    if (removeAvatar !== undefined && typeof removeAvatar !== 'boolean') {
      return res.status(400).json({ message: 'removeAvatar must be boolean.' });
    }

    if (avatarUrl !== undefined && avatarFile !== undefined) {
      return res.status(400).json({
        message: 'Use either avatarUrl or avatarFile, not both together.',
      });
    }

    if (removeAvatar === true) {
      deleteAvatarFile(userWithPassword.avatarFileName);
      userWithPassword.avatarFileName = null;
      userWithPassword.avatarUrl = null;
    }

    if (avatarUrl !== undefined) {
      const normalizedAvatarUrl = String(avatarUrl).trim();

      if (!normalizedAvatarUrl) {
        deleteAvatarFile(userWithPassword.avatarFileName);
        userWithPassword.avatarFileName = null;
        userWithPassword.avatarUrl = null;
      } else {
        if (!isValidHttpUrl(normalizedAvatarUrl)) {
          return res.status(400).json({ message: 'Avatar URL is invalid.' });
        }

        deleteAvatarFile(userWithPassword.avatarFileName);
        userWithPassword.avatarFileName = null;
        userWithPassword.avatarUrl = normalizedAvatarUrl;
      }
    }

    if (avatarFile !== undefined) {
      if (
        typeof avatarFile !== 'object' ||
        avatarFile === null ||
        Array.isArray(avatarFile)
      ) {
        return res.status(400).json({ message: 'avatarFile is invalid.' });
      }

      let nextAvatarFileName;

      try {
        nextAvatarFileName = saveAvatarFile(avatarFile);
      } catch (error) {
        return res.status(400).json({ message: error.message });
      }

      deleteAvatarFile(userWithPassword.avatarFileName);
      userWithPassword.avatarFileName = nextAvatarFileName;
      userWithPassword.avatarUrl = buildAvatarPublicUrl(req, nextAvatarFileName);
    }

    await userWithPassword.save();

    res.json({
      message: 'Profile updated.',
      user: serializeUser(userWithPassword),
    });
  } catch (error) {
    if (error?.code === 11000) {
      return res.status(409).json({ message: 'User with this email exists.' });
    }

    res.status(500).json({ message: 'Failed to update profile.' });
  }
});

app.patch('/api/auth/telegram', requireAuth, async (req, res) => {
  try {
    const telegramLinkCode = crypto.randomBytes(3).toString('hex').toUpperCase();
    const botMetadata = getTelegramBotMetadata();
    const telegramStartUrl = buildTelegramStartUrl(telegramLinkCode);

    req.user.telegramLinkCode = telegramLinkCode;
    req.user.telegramLinkCodeExpiresAt = new Date(Date.now() + 10 * 60 * 1000);
    await req.user.save();

    res.json({
      message:
        'Send this code to your Telegram bot within 10 minutes to connect Telegram.',
      telegramLinkCode,
      expiresAt: req.user.telegramLinkCodeExpiresAt,
      ...botMetadata,
      telegramStartUrl,
      instruction: telegramStartUrl
        ? 'Open the Telegram link and press Start to connect your account.'
        : botMetadata.telegramBotUsername
          ? `Open ${botMetadata.telegramBotUsername} and send this code as a message.`
          : 'Open your Telegram bot and send this code as a message.',
    });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to connect Telegram.' });
  }
});

app.get('/api/auth/telegram', requireAuth, async (req, res) => {
  try {
    const user = await User.findById(req.user._id).select(
      '+telegramLinkCode +telegramLinkCodeExpiresAt'
    );

    res.json({
      telegramConnected: Boolean(user.telegramChatId),
      telegramChatId: user.telegramChatId,
      pendingLinkCode: user.telegramLinkCode,
      pendingLinkCodeExpiresAt: user.telegramLinkCodeExpiresAt,
      ...getTelegramBotMetadata(),
      telegramStartUrl: buildTelegramStartUrl(user.telegramLinkCode),
    });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to load Telegram status.' });
  }
});

app.delete('/api/auth/telegram', requireAuth, async (req, res) => {
  try {
    req.user.telegramChatId = null;
    req.user.telegramUsername = null;
    req.user.telegramLinkCode = null;
    req.user.telegramLinkCodeExpiresAt = null;
    await req.user.save();

    res.json({
      message: 'Telegram disconnected.',
      user: serializeUser(req.user),
    });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to disconnect Telegram.' });
  }
});

app.post('/api/reminders', requireAuth, async (req, res) => {
  try {
    const {
      category = 'other',
      priority = 'medium',
      title,
      message = '',
      remindAt,
      recurrence,
    } = req.body;

    if (!allowedCategories.includes(category)) {
      return res.status(400).json({ message: 'Reminder category is invalid.' });
    }

    if (!allowedPriorities.includes(priority)) {
      return res.status(400).json({ message: 'Reminder priority is invalid.' });
    }

    if (!title || !String(title).trim()) {
      return res.status(400).json({ message: 'Title is required.' });
    }

    if (!remindAt) {
      return res.status(400).json({ message: 'Reminder time is required.' });
    }

    const parsedDate = new Date(remindAt);
    if (Number.isNaN(parsedDate.getTime())) {
      return res.status(400).json({ message: 'Reminder time is invalid.' });
    }

    if (parsedDate.getTime() <= Date.now()) {
      return res
        .status(400)
        .json({ message: 'Reminder time must be in the future.' });
    }

    let normalizedRecurrence;

    try {
      normalizedRecurrence = normalizeRecurrenceInput(recurrence, parsedDate);
    } catch (error) {
      return res.status(400).json({ message: error.message });
    }

    const reminder = await Reminder.create({
      user: req.user._id,
      category,
      priority,
      title: String(title).trim(),
      message: String(message).trim(),
      remindAt: parsedDate,
      recurrence:
        normalizedRecurrence || {
          frequency: 'none',
          daysOfWeek: [],
          time: null,
          interval: 1,
          dayOfMonth: null,
          anchorDate: null,
        },
    });

    res.status(201).json(reminder);
  } catch (_error) {
    res.status(500).json({ message: 'Failed to create reminder.' });
  }
});

app.patch('/api/reminders/bulk', requireAuth, async (req, res) => {
  try {
    const { reminderIds, action, category, priority } = req.body;

    if (!Array.isArray(reminderIds) || reminderIds.length === 0) {
      return res.status(400).json({ message: 'reminderIds is required.' });
    }

    const uniqueReminderIds = [...new Set(reminderIds.map(String))];
    if (uniqueReminderIds.some((id) => !isValidObjectId(id))) {
      return res.status(400).json({ message: 'One or more reminderIds are invalid.' });
    }

    const normalizedAction = String(action || '').trim();
    if (
      ![
        'complete',
        'delete',
        'setCategory',
        'setPriority',
        'archive',
        'unarchive',
      ].includes(normalizedAction)
    ) {
      return res.status(400).json({ message: 'Bulk action is invalid.' });
    }

    const filters = {
      _id: { $in: uniqueReminderIds },
      user: req.user._id,
    };

    if (normalizedAction === 'delete') {
      const result = await Reminder.deleteMany(filters);

      return res.json({
        message: 'Bulk reminder action completed.',
        action: normalizedAction,
        matchedCount: uniqueReminderIds.length,
        modifiedCount: result.deletedCount,
      });
    }

    const update = {};

    if (normalizedAction === 'complete') {
      filters.remindAt = { $lte: new Date() };
      filters.isArchived = false;

      update.isCompleted = true;
      update.completedAt = new Date();
      update.isTriggered = true;
      update.triggeredAt = new Date();
      update.isArchived = false;
      update.archivedAt = null;
    }

    if (normalizedAction === 'setCategory') {
      if (!allowedCategories.includes(category)) {
        return res.status(400).json({ message: 'Reminder category is invalid.' });
      }

      update.category = category;
    }

    if (normalizedAction === 'setPriority') {
      if (!allowedPriorities.includes(priority)) {
        return res.status(400).json({ message: 'Reminder priority is invalid.' });
      }

      update.priority = priority;
    }

    if (normalizedAction === 'archive') {
      update.isArchived = true;
      update.archivedAt = new Date();
    }

    if (normalizedAction === 'unarchive') {
      update.isArchived = false;
      update.archivedAt = null;
    }

    const result = await Reminder.updateMany(filters, { $set: update });

    res.json({
      message: 'Bulk reminder action completed.',
      action: normalizedAction,
      matchedCount: result.matchedCount,
      modifiedCount: result.modifiedCount,
    });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to process bulk reminder action.' });
  }
});

app.patch('/api/reminders/:id', requireAuth, async (req, res) => {
  try {
    const {
      category,
      priority,
      title,
      message,
      remindAt,
      recurrence,
      isTriggered,
      isCompleted,
      isArchived,
    } = req.body;

    if (!isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Reminder id is invalid.' });
    }

    const update = {};

    if (category !== undefined) {
      if (!allowedCategories.includes(category)) {
        return res
          .status(400)
          .json({ message: 'Reminder category is invalid.' });
      }

      update.category = category;
    }

    if (priority !== undefined) {
      if (!allowedPriorities.includes(priority)) {
        return res
          .status(400)
          .json({ message: 'Reminder priority is invalid.' });
      }

      update.priority = priority;
    }

    if (title !== undefined) {
      if (!String(title).trim()) {
        return res.status(400).json({ message: 'Title is required.' });
      }

      update.title = String(title).trim();
    }

    if (message !== undefined) {
      update.message = String(message).trim();
    }

    const existingReminder = await Reminder.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!existingReminder) {
      return res.status(404).json({ message: 'Reminder not found.' });
    }

    if (remindAt !== undefined) {
      const parsedDate = new Date(remindAt);

      if (Number.isNaN(parsedDate.getTime())) {
        return res.status(400).json({ message: 'Reminder time is invalid.' });
      }

      if (parsedDate.getTime() <= Date.now()) {
        return res
          .status(400)
          .json({ message: 'Reminder time must be in the future.' });
      }

      update.remindAt = parsedDate;
    }

    if (recurrence !== undefined) {
      const recurrenceBaseDate =
        update.remindAt !== undefined ? update.remindAt : existingReminder.remindAt;

      try {
        update.recurrence = normalizeRecurrenceInput(recurrence, recurrenceBaseDate);
      } catch (error) {
        return res.status(400).json({ message: error.message });
      }
    }

    if (
      recurrence === undefined &&
      update.remindAt !== undefined &&
      existingReminder.recurrence?.frequency &&
      existingReminder.recurrence.frequency !== 'none'
    ) {
      update['recurrence.anchorDate'] = update.remindAt;

      if (existingReminder.recurrence.frequency === 'monthly') {
        update['recurrence.dayOfMonth'] = update.remindAt.getDate();
      }
    }

    if (isTriggered !== undefined) {
      if (typeof isTriggered !== 'boolean') {
        return res.status(400).json({ message: 'isTriggered must be boolean.' });
      }

      update.isTriggered = isTriggered;
      update.triggeredAt = isTriggered ? new Date() : null;
    }

    if (isCompleted !== undefined) {
      if (typeof isCompleted !== 'boolean') {
        return res.status(400).json({ message: 'isCompleted must be boolean.' });
      }

      update.isCompleted = isCompleted;
      update.completedAt = isCompleted ? new Date() : null;

      if (isCompleted) {
        update.isTriggered = true;
        update.triggeredAt = update.triggeredAt || new Date();
      }
    }

    if (isArchived !== undefined) {
      if (typeof isArchived !== 'boolean') {
        return res.status(400).json({ message: 'isArchived must be boolean.' });
      }

      update.isArchived = isArchived;
      update.archivedAt = isArchived ? new Date() : null;
    }

    if (
      (update.remindAt !== undefined &&
        new Date(update.remindAt).getTime() > Date.now()) ||
      update.isTriggered === false
    ) {
      update.isTriggered = false;
      update.triggeredAt = null;
      update.isDelivered = false;
      update.deliveredAt = null;
      update.isCompleted = false;
      update.completedAt = null;
    }

    const nextRemindAt =
      update.remindAt !== undefined ? update.remindAt : existingReminder.remindAt;
    const nextIsTriggered =
      update.isTriggered !== undefined
        ? update.isTriggered
        : existingReminder.isTriggered;

    if (nextIsTriggered && new Date(nextRemindAt).getTime() > Date.now()) {
      return res.status(400).json({
        message: 'Triggered reminder cannot have a future reminder time.',
      });
    }

    if (
      update.isCompleted === true &&
      new Date(nextRemindAt).getTime() > Date.now()
    ) {
      return res.status(400).json({
        message: 'Completed reminder cannot have a future reminder time.',
      });
    }

    if (Object.keys(update).length === 0) {
      return res.status(400).json({ message: 'No fields to update.' });
    }

    const reminder = await Reminder.findOneAndUpdate(
      {
        _id: req.params.id,
        user: req.user._id,
      },
      update,
      {
        new: true,
        runValidators: true,
      }
    );

    res.json(reminder);
  } catch (_error) {
    res.status(500).json({ message: 'Failed to update reminder.' });
  }
});

app.patch('/api/reminders/:id/trigger', requireAuth, async (req, res) => {
  try {
    if (!isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Reminder id is invalid.' });
    }

    const existingReminder = await Reminder.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!existingReminder) {
      return res.status(404).json({ message: 'Reminder not found.' });
    }

    if (existingReminder.isTriggered) {
      return res.status(400).json({ message: 'Reminder already triggered.' });
    }

    if (existingReminder.isArchived) {
      return res.status(400).json({ message: 'Archived reminder cannot be triggered.' });
    }

    if (new Date(existingReminder.remindAt).getTime() > Date.now()) {
      return res.status(400).json({
        message: 'Reminder cannot be triggered before its scheduled time.',
      });
    }

    const nextRecurringRemindAt = getNextRecurringRemindAt(
      existingReminder,
      new Date()
    );

    if (nextRecurringRemindAt) {
      const reminder = await Reminder.findOneAndUpdate(
        {
          _id: req.params.id,
          user: req.user._id,
        },
        {
          remindAt: nextRecurringRemindAt,
          isTriggered: false,
          triggeredAt: new Date(),
          isDelivered: false,
          deliveredAt: null,
          isCompleted: false,
          completedAt: null,
        },
        { new: true }
      );

      return res.json(reminder);
    }

    const reminder = await Reminder.findOneAndUpdate(
      {
        _id: req.params.id,
        user: req.user._id,
      },
      {
        isTriggered: true,
        triggeredAt: new Date(),
        isCompleted: true,
        completedAt: new Date(),
      },
      { new: true }
    );

    res.json(reminder);
  } catch (_error) {
    res.status(500).json({ message: 'Failed to update reminder.' });
  }
});

app.delete('/api/reminders/:id', requireAuth, async (req, res) => {
  try {
    if (!isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Reminder id is invalid.' });
    }

    const reminder = await Reminder.findOneAndDelete({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!reminder) {
      return res.status(404).json({ message: 'Reminder not found.' });
    }

    res.json({ message: 'Reminder deleted.' });
  } catch (_error) {
    res.status(500).json({ message: 'Failed to delete reminder.' });
  }
});

const PORT = process.env.PORT || 5000;
const MONGODB_URI = process.env.MONGODB_URI;

if (!MONGODB_URI) {
  throw new Error('MONGODB_URI is not set in server/.env');
}

if (!AUTH_SECRET) {
  throw new Error('AUTH_SECRET is not set in server/.env');
}

mongoose
  .connect(MONGODB_URI)
  .then(() => {
    if (TELEGRAM_BOT_TOKEN) {
      setInterval(processDueReminders, 30 * 1000);
      setInterval(processTelegramLinkUpdates, 10 * 1000);
      processDueReminders().catch((error) => {
        console.error('Initial Telegram reminder check failed:', error.message);
      });
      processTelegramLinkUpdates().catch((error) => {
        console.error('Initial Telegram link check failed:', error.message);
      });
    } else {
      console.warn(
        'TELEGRAM_BOT_TOKEN is not set in server/.env. Telegram features are disabled.'
      );
    }

    app.listen(PORT, () => {
      console.log(`Reminder API running on http://localhost:${PORT}`);
    });
  })
  .catch((error) => {
    console.error('MongoDB connection failed:', error.message);
  });
