'use strict';
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('wiztri', {
  scan: (root, opts) => ipcRenderer.invoke('scan', root, opts),
  listDrives: () => ipcRenderer.invoke('list-drives'),
  openPath: (target) => ipcRenderer.invoke('open-path', target),
  isAdmin: () => ipcRenderer.invoke('is-admin'),
  relaunchAdmin: () => ipcRenderer.invoke('relaunch-admin'),
  filesAll: (root, offset, limit, q, metric) => ipcRenderer.invoke('files-all', root, offset, limit, q, metric),
  exportCsv: (root) => ipcRenderer.invoke('export-csv', root),
  // Kembalikan fungsi unsub.
  onProgress: (cb) => {
    const handler = (_e, data) => cb(data);
    ipcRenderer.on('scan-progress', handler);
    return () => ipcRenderer.removeListener('scan-progress', handler);
  },
});
