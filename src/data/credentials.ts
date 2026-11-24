import { createSignal } from "solid-js";

// The student's own `Login` details (not the SSH account), saved so scripted
// runs like enrolling a whole class profile can log in by themselves.
// Memory only: gone when the app closes, never written to storage, same as
// the SSH password in `username.ts`.
export type Credentials = {
  idNumber: string;
  accessCode: string;
  ssnLast4: string;
  // MMDDAAAA, as the remote expects it.
  birthDate: string;
};

const [credentials, setCredentials] = createSignal<Credentials | null>(null);

export { credentials };

export function saveCredentials(value: Credentials) {
  setCredentials(value);
}

// Called when the remote rejects them, so a retry never resends bad details.
export function forgetCredentials() {
  setCredentials(null);
}
