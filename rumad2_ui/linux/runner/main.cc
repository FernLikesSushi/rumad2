#include "my_application.h"

int main(int argc, char** argv) {
  // The window freezes on native Wayland (seen on COSMIC), so prefer
  // XWayland. GDK_BACKEND still overrides this.
  // TODO: Remove this once github.com/flutter/flutter/issues/197297 is resolved
  gdk_set_allowed_backends("x11,*");
  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
