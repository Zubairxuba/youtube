#!/bin/bash
# warp.sh hide|show  -- hide the terminal (Warp) during a screen recording, then bring it back
osascript -l JavaScript -e "ObjC.import('AppKit'); var a = \$.NSRunningApplication.runningApplicationsWithBundleIdentifier('dev.warp.Warp-Stable').firstObject; a.$1 ? '' : ''; '$1'=='hide' ? a.hide : a.unhide; 'ok'"
