import { t } from "../../i18n";
import { classEditorState, selectedProfile } from "../../data/classEditor";
import { Plus } from "@lucide/solid";

export function AddToProfileButton(props: { onAdd: () => void }) {
  return (
    <div
      class="tooltip"
      // disable tooltip if selectedProfile is valid
      data-tip={selectedProfile() ? undefined : t().addToClassProfileDisabledHint}
    >
      <button
        class="btn btn-square btn-sm"
        aria-label={t().addToClassProfile(classEditorState().selectedProfileName ?? "")}
        disabled={!selectedProfile()}
        onClick={() => props.onAdd()}
      >
        <Plus class="size-4" />
      </button>
    </div>
  );
}
