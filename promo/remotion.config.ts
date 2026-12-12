import { Config } from "@remotion/cli/config";

// PNG frames keep the fine Arabic vowel marks crisp before h264 encoding.
Config.setVideoImageFormat("png");
Config.setOverwriteOutput(true);
