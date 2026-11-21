import { t } from "../i18n";
import { onResult } from "../data/tui";
import { NoticeDialog, createDialog } from "./NoticeDialog";

// Pops the error/notice dialog for each settled `data/tui.ts` result.
// Mounted once globally (App.tsx) so failures surface on any route.
export function TuiDialogHandler() {
  const { dialog, show, close } = createDialog();

  onResult((r) => {
    if ("err" in r) show({ title: () => t().errorTitle, message: String(r.err) });
    else if ("ok" in r && r.ok.dialog?.kind === "Notice") show({ title: () => t().noticeTitle, message: r.ok.dialog.message });
  });

  return <NoticeDialog dialog={dialog()} onClose={close} />;
}
