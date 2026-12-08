# Scroll position dots for one output: a dot per column of its active
# workspace, with the active column charged blue. That reads as "column 4 of
# 5". (niri 26.04 only reports positions for floating windows, so there is no
# way to tell which columns are actually on screen.)
#
# Reads `niri msg --json event-stream` and folds it into a copy of niri's
# window/workspace state, so nothing is polled. niri re-sends window layouts
# whenever columns are added, removed, resized or reordered.
#
# Args: $out (connector name), $cur / $off (colours for the active / other dots).

def key: tostring;

def apply($e):
  if $e.WorkspacesChanged then
    .ws = ($e.WorkspacesChanged.workspaces | map({ key: (.id | key), value: . }) | from_entries)
  elif $e.WorkspaceActivated then
    ($e.WorkspaceActivated.id | key) as $id
    | .ws[$id].output as $o
    | .ws |= map_values(if .output == $o then .is_active = ((.id | key) == $id) else . end)
  elif $e.WorkspaceActiveWindowChanged then
    ($e.WorkspaceActiveWindowChanged.workspace_id | key) as $id
    | if .ws[$id] then .ws[$id].active_window_id = $e.WorkspaceActiveWindowChanged.active_window_id else . end
  elif $e.WindowsChanged then
    .win = ($e.WindowsChanged.windows | map({ key: (.id | key), value: . }) | from_entries)
  elif $e.WindowOpenedOrChanged then
    .win[$e.WindowOpenedOrChanged.window.id | key] = $e.WindowOpenedOrChanged.window
  elif $e.WindowClosed then
    .win |= del(.[$e.WindowClosed.id | key])
  elif $e.WindowLayoutsChanged then
    reduce $e.WindowLayoutsChanged.changes[] as [$id, $layout] (.;
      if .win[$id | key] then .win[$id | key].layout = $layout else . end)
  else . end;

def dot($color): "<span color=\"\($color)\">●</span>";

def render:
  ([.ws[] | select(.output == $out and .is_active)] | first) as $w
  | if $w == null then { text: "" } else
      [ .win[]
        | select(.workspace_id == $w.id and (.is_floating | not))
        | select(.layout.pos_in_scrolling_layout != null) ]
      | group_by(.layout.pos_in_scrolling_layout[0])
      | map(map(.id) | index($w.active_window_id) != null)
      | if length < 2 then { text: "" } else
          index(true) as $i
          | {
              text: map(if . then dot($cur) else dot($off) end) | join(" "),
              tooltip: (if $i == null then "\(length) columns"
                        else "Column \($i + 1) of \(length)" end)
            }
        end
    end;

foreach inputs as $e (
  { ws: {}, win: {}, last: null, emit: null };
  apply($e)
  | render as $r
  | if $r == .last then .emit = null else .last = $r | .emit = $r end;
  .emit // empty
)
