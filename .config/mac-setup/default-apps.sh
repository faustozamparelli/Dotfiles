#!/bin/bash
# Open Markdown files from Finder in VS Code (rendered by its preview).
# Idempotent: changes nothing when VS Code already handles Markdown.
set -euo pipefail

app="/Applications/Visual Studio Code.app"
[[ -d "$app" ]] || exit 0

osascript -l JavaScript - "$app" <<'EOF'
ObjC.import("AppKit");
function run(argv) {
  const ws = $.NSWorkspace.sharedWorkspace;
  const app = $.NSURL.fileURLWithPath(argv[0]);
  const type = $.NSClassFromString("UTType").typeWithIdentifier("net.daringfireball.markdown");
  if (type.isNil()) return;
  // JXA returns a truthy nil wrapper, not null, when no app handles the type.
  const current = ws.URLForApplicationToOpenContentType(type);
  if (!current.isNil() && current.path.js === argv[0]) return;
  ws.setDefaultApplicationAtURLToOpenContentTypeCompletionHandler(app, type, null);
  delay(1);
  const now = ws.URLForApplicationToOpenContentType(type);
  if (!now.isNil() && now.path.js === argv[0]) {
    console.log("Markdown files now open in VS Code.");
  } else {
    console.log("Could not make VS Code the Markdown default; the next sync retries.");
  }
}
EOF
