// fs-util.mjs — tiny shared file helpers for the recorder CLIs.

import { access } from 'fs/promises';

export async function pathExists(p) {
  try {
    await access(p);
    return true;
  } catch {
    return false;
  }
}
