import { open, save } from "@tauri-apps/plugin-dialog";
import { readTextFile, writeTextFile } from "@tauri-apps/plugin-fs";
import { classEditorState, saveClassProfile, selectClassProfile, selectedProfile, type ClassProfile } from "./classEditor";
import { showToast } from "./toast";
import { hapticNotify } from "../haptics";
import { t } from "../i18n";

// File format: one profile and the name it was saved under.
interface ProfileFile {
  name: string;
  profile: ClassProfile;
}

const FILTERS = [{ name: "JSON", extensions: ["json"] }];

// Saves the selected profile to a file the user picks. Cancelling does nothing.
export async function exportProfileToFile() {
  const name = classEditorState().selectedProfileName;
  const profile = selectedProfile();
  if (name === null || !profile) return;
  try {
    const path = await save({ defaultPath: `${name}.json`, filters: FILTERS });
    if (path === null) return;
    await writeTextFile(path, JSON.stringify({ name, profile } satisfies ProfileFile, null, 2));
    showToast(t().profileExported(name));
    hapticNotify("success");
  } catch (err) {
    showToast(t().profileExportFailed(String(err)));
    hapticNotify("error");
  }
}

// Adds and selects the profile in a file the user picks. A name already taken
// by different courses gets " (2)", " (3)", ... appended.
export async function importProfileFromFile() {
  try {
    const path = await open({ multiple: false, directory: false, filters: FILTERS });
    if (path === null) return;
    const { name, profile }: ProfileFile = JSON.parse(await readTextFile(path));
    if (!name || !Array.isArray(profile?.courses)) throw new Error("not a class profile file");

    const profiles = classEditorState().profiles;
    const same = (n: string) => JSON.stringify(profiles[n]) === JSON.stringify(profile);
    let target = name;
    for (let n = 2; target in profiles && !same(target); n++) target = `${name} (${n})`;

    saveClassProfile(target, profile);
    selectClassProfile(target);
    showToast(t().profileImported(target));
    hapticNotify("success");
  } catch (err) {
    showToast(t().profileImportFailed(String(err)));
    hapticNotify("error");
  }
}
