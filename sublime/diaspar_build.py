import os

import sublime_plugin


class DiasparBuildContext(sublime_plugin.EventListener):
    def on_query_context(self, view, key, operator, operand, match_all):
        if key != 'diaspar_build_shortcuts':
            return None
        # $folder in the build system is the first open folder, even when
        # Sublime opened the folder directly instead of its project file.
        window = view.window()
        folders = window.folders() if window else []
        return bool(folders and view.settings().get('diaspar_build_shortcuts', True)
                    and os.path.isfile(os.path.join(folders[0], 'Diaspar.sublime-project')))
