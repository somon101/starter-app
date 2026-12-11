// Мост между окном Студии и main.js (git, файлы, проекты).
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('studio', {
  catalog: () => ipcRenderer.invoke('catalog'),
  check: () => ipcRenderer.invoke('updates:check'),
  accept: () => ipcRenderer.invoke('updates:accept'),
  chooseRepo: () => ipcRenderer.invoke('repo:choose'),
  cloneRepo: (url) => ipcRenderer.invoke('repo:clone', url),
  resetRepo: () => ipcRenderer.invoke('repo:reset'),
  openPath: (rel) => ipcRenderer.invoke('open:path', rel),
  openUrl: (url) => ipcRenderer.invoke('open:url', url),
  createProject: (p) => ipcRenderer.invoke('project:create', p),
  addRule: (id, text) => ipcRenderer.invoke('project:rule', id, text),
  saveComponent: (c, push) => ipcRenderer.invoke('component:save', c, push),
  saveRules: (doc) => ipcRenderer.invoke('rules:save', doc),
  pushRules: () => ipcRenderer.invoke('rules:push'),
  takeColor: (key, use) => ipcRenderer.invoke('tokens:take', key, use),
  mockupMeta: (id, patch) => ipcRenderer.invoke('mockup:meta', id, patch),
  pushProjects: () => ipcRenderer.invoke('projects:push'),
  onChanged: (fn) => ipcRenderer.on('changed', () => fn()),
  onUpdates: (fn) => ipcRenderer.on('updates', (_e, u) => fn(u)),
});
