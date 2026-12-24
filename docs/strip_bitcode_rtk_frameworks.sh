#!/bin/bash
#
# Vendor maintenance utility (formerly ios/Frameworks/run_commands.sh in the
# upstream Yucheng plugin). NOT part of the build or runtime — kept here for
# reference. Only needed if the RTKLEFoundation / RTKOTASDK frameworks are ever
# re-fetched from the vendor and ship with a Bitcode segment, which Xcode 15+
# rejects. Run once to strip Bitcode from the two frameworks:
#
#   ./strip_bitcode_rtk_frameworks.sh <path-to-RTKLEFoundation-dir> <path-to-RTKOTASDK-dir>
#
# The current vendored frameworks under ios/Frameworks/ are already stripped.

echo "Number of arguments: $#"
echo "First argument: $1"
echo "Second argument: $2"

# Check whether this runs in a terminal
#if [ -z "$TERM_PROGRAM" ]; then
#    # Not in a terminal: open the script in a new one
#    open -a Terminal.app "$0"
#    exit 0
#fi

# Check that two arguments were given
if [ $# -ne 2 ]; then
    echo "Error: give two paths as arguments."
    read -p "Press Enter to exit..."
    exit 1
fi

# Read the two paths
path1="$1"
path2="$2"

# Command 1: change to the first path
cd "$path1"
# Check that the command succeeded
if [ $? -ne 0 ]; then
    echo "Command 1 (change to $path1) failed"
    read -p "Press Enter to exit..."
    exit 1
fi

# Command 2: check RTKLEFoundation for bitcode
otool -l RTKLEFoundation | grep __LLVM | wc -l
if [ $? -ne 0 ]; then
    echo "Command 2 (check RTKLEFoundation for bitcode) failed"
    read -p "Press Enter to exit..."
    exit 1
fi

# Command 3: remove the bitcode from RTKLEFoundation
xcrun bitcode_strip -r RTKLEFoundation -o RTKLEFoundation
if [ $? -ne 0 ]; then
    echo "Command 3 (remove the bitcode from RTKLEFoundation) failed"
    read -p "Press Enter to exit..."
    exit 1
fi

# Command 4: change to the second path
cd "$path2"
if [ $? -ne 0 ]; then
    echo "Command 4 (change to $path2) failed"
    read -p "Press Enter to exit..."
    exit 1
fi

# Command 5: check RTKOTASDK for bitcode
otool -l RTKOTASDK | grep __LLVM | wc -l
if [ $? -ne 0 ]; then
    echo "Command 5 (check RTKOTASDK for bitcode) failed"
    read -p "Press Enter to exit..."
    exit 1
fi

# Command 6: remove the bitcode from RTKOTASDK
xcrun bitcode_strip -r RTKOTASDK -o RTKOTASDK
if [ $? -ne 0 ]; then
    echo "Command 6 (remove the bitcode from RTKOTASDK) failed"
    read -p "Press Enter to exit..."
    exit 1
fi

echo "All commands succeeded"
#read -p "Press Enter to exit..."
exit 0 
    
