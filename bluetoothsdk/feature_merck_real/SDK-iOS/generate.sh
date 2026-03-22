#!/bin/bash

workspace="CICommonDeviceSDK.xcworkspace"
output="./Builds/$(date +%F)"
iosArchivePath="$output/Debug-iphoneos"
simulatorArchivePath="$output/Debug-iphonesimulator"
frameworkOutput="$output/CICommonDeviceSDK.xcframework"
frameworkPath="CICommonDeviceSDK.framework"
failedRegex='\*\* BUILD FAILED \*\*'
xcFailedRegex='^((?!hede).)*$'
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m'
BLUE='\033[0;36m'
NC='\033[0m' # No color

cleanup='true'
if [[ $1 == '--keep-frameworks' ]]
then
	cleanup='false'
fi

echo "Building to: ${BLUE}$output${NC} at $(date)"

processStartTime="$(date -u +%s)"

if [[ ! -d "$output" ]]
then
	echo "${ORANGE}No Output Directory.  Creating...${NC}"
	mkdir -p $output	
fi


rm -rf $output/*

# Build the two frameworks: ios/device and simulator
echo "Building iPhone Simulator Framework"
startTime="$(date -u +%s)"
error="$(xcodebuild -workspace $workspace -scheme Release -sdk iphonesimulator ONLY_ACTIVE_ARCH=NO BUILD_DIR=$output SKIP_INSTALL=NO clean build 2>&1 > /dev/null)"

if [[ $error =~ $failedRegex ]]
then
	echo "${RED}Error Building iPhone Simulator Framework${NC}"
	echo "$error"
	exit 1
fi

endTime="$(date -u +%s)"
elapsed="$(($endTime-$startTime))"
echo "${GREEN}Completed Building iPhone Simulator Framework${NC} ($elapsed seconds)"

echo "Building iPhone Device Framework"
startTime="$(date -u +%s)"
error="$(xcodebuild -workspace $workspace -scheme Release -sdk iphoneos ONLY_ACTIVE_ARCH=NO BUILD_DIR=$output SKIP_INSTALL=NO clean build 2>&1 > /dev/null)"

if [[ $error =~ $failedRegex ]]
then
	echo "${RED}Error Building iPhone Device Framework${NC}"
	echo "$error"
	exit 1
fi

endTime="$(date -u +%s)"
elapsed="$(($endTime-$startTime))"
echo "${GREEN}Completed Building iPhone Device Framework${NC} ($elapsed seconds)"

# combine the frameworks into a single xc framework
echo "Building XCFramework"
startTime="$(date -u +%s)"
error="$(xcodebuild -create-xcframework -framework $simulatorArchivePath/$frameworkPath -framework $iosArchivePath/$frameworkPath -output $frameworkOutput 2>&1 > /dev/null)" 
if [[ $error =~ xcFailedRegex ]]
then
	echo "${RED}Error Building XCFramework${NC}"
	echo "$error"
	exit 1
fi

endTime="$(date -u +%s)"
elapsed="$(($endTime-$processStartTime))"

if [[ $cleanup == 'true' ]]; then
	rm -rf $output/Debug-iphoneos
	rm -rf $output/Debug-iphonesimulator
else
	echo "${ORANGE}Skipping Cleanup${NC}"
fi

echo "${GREEN}Completed Building XCFramework in ${ORANGE}$elapsed seconds${NC}"
echo "XCFramework located: ${BLUE}$frameworkOutput${NC}"
echo "Build folder: ${BLUE}open $output${NC}"

open $output



