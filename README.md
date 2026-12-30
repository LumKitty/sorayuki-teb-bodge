# Migrated to Codeberg - Fuck AI

https://codeberg.org/LumKitty/sorayuki-teb-bodge

The release on github may no-longer be the latest

# Sorayuki TEB Bodge

This is my personal fork of Sorayuki 0.7.4.5 it adds a new "protocol" for Twitch Enhanced Broadcast. It's really just RTMP but with some extra bullshit.  
Instead of supplying the URL to twitch you give a command to run on your local system, with the intent of doing the authentication yourself and returning the result as a short bit of JSON containing the real auth URL and the new stream key.

This allows you to use Twitch Enhanced Broadcast, in a limited form, from inside the Sorayuki plugin, freeing up your main OBS encoder for e.g. Altstream local transcoding

### IT DOES NOT ADD LOCAL TRANSCODING SUPPORT TO SORAYUKI - Single encode only

### IT IS ALSO AN INCREDIBLY JANK METHOD - You have been warned

This is only useful if you stream in >1080p with HEVC (H.265) encoding. Twitch in their infinite wisdom decided that the only way you could get HEVC is if you use Enhanced Broadcast and let them control your encoder settings. 

It is also only useful if you have guaranteed 2K server-side transcoding enabled on your account, or if you literally do not care about also offering a H.264 stream to your Twitch viewers. This should be available to all partners, but they also randomly gave this to some Affiliates, which is why I have it!

<img width="1414" height="379" alt="image" src="https://github.com/user-attachments/assets/8ca80737-9abd-4a72-9d99-636090a6661c" />

## How to use

1) Install this DLL and PDB on top of an existing working Sorayuki 0.7.x installation (OBS\obs-plugins\64bit\obs-multi-rtmp.dll on a portable install)
2) You will need a script or exe that handles TEB setup and authentication for you, an example Powershell script is included with the plugin
3) Change the protocol from RTMP to Twitch Enhanced Broadcast
4) Change the URL to the full commandline needed to run your script, including any commandline parameters needed - Your stream key will be appended to this commandline
   - If using the example script use e.g. `pwsh.exe "C:\Scripts\TEBBodge.ps1" 2560 1440 60` assuming you are streaming at 2560x1440@60fps
5) Save your changes, start up a session, and pray
6) If using the example script you can also use -ShowAll to see the full input and result JSON and the JSON that is returned to Sorayuki

Your final config should look something like this:

<img width="915" height="980" alt="image" src="https://github.com/user-attachments/assets/a4801278-893e-4a8a-a292-b1319b5fb906" />

Make sure you do a test stream, and that you check all encodes, not just your HEVC encode. The slightest misconfiguration of your HEVC encode can make Twitch do weird things

Good luck!

## FAQ

### Do I need to modify the example auth script to use this?
No. It works fine, and provided you pass it the correct resolution and frame rate (and, of course, stream key) it should work for all circumstances.  
That said, PowerShell scripts are slow to start and not very efficient, and I do eventually plan to replace it with something better. Also if you are on Linux you'll probably want something other than PowerShell.

### Script runs OK but it fails to connect afterwards / server closed the connection
If your resolution, framerate, video bitrate, video format, audio bitrate and audio format do not exactly match what Twitch told you to use in its reply then they will just disconnect you without warning. If you're using the example script, run it with -ShowAll and then check OBS logs after it fails, then Help -> Log Files -> Show Current Log. It will show you a JSON response from Twitch that has the desired settings. Configure Sorayuki to match.
Common errors include different values for keyframes, b-frames and audio bitrate

### How can I test the example auth script and what should it return?
open up a powershell window and run:
```C:\Scripts\TEBBodge.ps1 2560 1440 60 your_stream_key```
It should return JSON that looks something like this:
```
{
  "Key":"v2_********************************",
  "server":"rtmp://ingest.global-contribute.live-video.net/app/",
  "use_auth":false
}
```
### I want to stream 1920x1080 HEVC how do I do this?
You can't. As well as locking HEVC behind Enhanced Broadcast, Twitch also made it so they only give you HEVC if your resolution is greater than 1920x1080.    

### Ok, what resolution should I stream at to use HEVC?
For most folk, I'd recommend just using either 2048x1152 or 2560x1440 which are both 16:9 aspect ratios.  
That said the way Twitch decide whether or not to allow HEVC is very dumb and open to manipulation, especially if you're willing to stream in a non-standard aspect ratio. Simply multiply your X and Y values and if the result is > 2,073,600 (1920*1080) then Twitch will give you HEVC. Remember to stick to powers of 8 (or ideally 16) when doing this or your encoder may run into issues. Even 1936x1080 is enough to trigger HEVC.

For more information see [this Reddit post](https://www.reddit.com/r/Twitch/comments/1rqv6u3/fun_with_the_2k_beta_and_ultrawide_2k_1080p_is_a/) I wrote a while back about how to manipulate TEB.

### I want to stick to 1920x1080 should I use this mod?
Probably not. 
If you're a Twitch partner with guaranteed server-side transcode at <=1080 then you can use vanilla Sorayuki
If you don't care about server-side transcode on Twitch, then use vanilla Sorayuki
If you want local transcoding on Twitch and Altstream then use [Lain's script](https://codeberg.org/LainVT/altstream-multistream-script)

### I stream HEVC to Twitch but I want local transcode for both Twitch and Altstream as Twitch have not blessed my account with server-side 2K transcoding, should I use this mod?
Almost certainly not. This mod does not add multitrack encoding to Sorayuki. You probably shouldn't stream a HEVC-exclusive stream to Twitch as many viewers with misconfigured browsers or without paid plugins in their OS can't view HEVC streams at all! Again [Lain's script](https://codeberg.org/LainVT/altstream-multistream-script) will probably work better for you

### Why did you make this then?
I exclusively stream in ultrawide HEVC on twitch, which requires enhanced broadcast, but I wanted to support AltStream local transcoding on my stream so that AltStream users with low bandwidth can select a lower bitrate encode. As I have 2k server side transcoding permanently enabled on my Twitch account I don't need to actually do a multitrack encode for Twitch any more, in fact I literally can't! I wanted more fine grained control over my encoding settings and what resolutions I send  

### Can I change any of the encoding settings, e.g. use a different GPU
In the vast majority of cases using a different GPU to what your games run on typically tanks performance. Modern GPUs have dedicated video encoding hardware that does not compete with your game for performance.
That said, Yes you can use AMD or Intel instead of NVENC, you might get away with different quality settings too. Beyond that you will need to experiment and see what works. Be sure to check the other encodes and ensure they all work. Twitch might disconnect you, or it might be accepted and then weird shit happens! Test, test, and test again!  

### OBS hangs while the script runs
Yes. I did say this was jank. In a future version I may figure out a better way

### Wouldn't it be more efficient to do the auth natively in C++
Yes. However I haven't touched C++ since the 90s and barely remember how to use it, so I shunted the hard part out to an external script so as not to have to deal with this. Feel free to take this idea and do something natively, I'll probably use yours instead of mine if you do!  
Start in push-widget.cpp at line 295

### The Twitch 720p encode is green
Ensure the H.265 encoding profile is set to "main" and not "main10"

### Does the plugin work in Linux
Frankly, I don't even know if it compiles in Linux!  
It *should* do! I haven't figured out how to make a Linux build yet. Any help and advice here is appreciated!

### Does the example script work in Linux
Probably. It's written in PowerShell, but yes it should work fine provided you have PowerShell installed, probably call it something like:
`/bin/pwsh ~/Scripts/TEBBodge.ps1" 2560 1440 60`
You could also modify this script: https://github.com/Windows81/Universal-OBS-Enhanced-Broadcast - If you do, please send it and I'll add it to the release

### Isn't Sorayuki AI now? Why are you using this with Altstream? / are you using AI? / My slop detector found AI references this repo
tl;dr - To the best of my knowledge and belief this mod is AI free, as it's forked from a pre-AI release of Sorayuki and I did not use AI to mod it

Sorayuki went full AI copilot/claude slop refactor in the 0.8.x branch. This project is forked from GreyGooGlitch's fork of **0.7.4.5 which is generally accepted in the community as the last AI-free version** of the plugin, however there is one [problematic commit](https://github.com/graygooglitch/obs-multi-rtmp/commit/8ebabfb0f4357c179be3564419c6fa9239b6f01d)  

This commit has a "co-authored by copilot". However Microsoft added a "feature" around this time that added co-pilot as a co-contributor regardless of whether or not you actually used it. Unfortunately this means that that co-author can neither prove, nor disprove, AI use.  

**I am trusting that the fork generally accepted as AI-free is actually AI-free** as people who are better at spotting AI than me have said as such, and this is the version of Sorayuki that gets recommended in the Altstream discord  

There was also a [skills.md](https://github.com/graygooglitch/obs-multi-rtmp/blob/master/.github/skills/upgrade-deps/SKILL.md) file which I believe was eventually used for the 0.8 refactor. I've deleted this file as I have no use for it. To be frank I don't know exactly what this file did!

I have not used AI in any of my additions. Normally I stream my development process to prove this, however as this bodge required regular pasting of my real stream key in cleartext it was unsafe to do so. You can still check my other software dev VODs for AI-free software dev  

Honestly the fact that I chose to shell out to a powershell script rather than figure out how to make a webrequest in C++ should be evidence that I didn't slop my additions. They're 100% human-made shitty code!  

Annoyingly SocksTheWolf's AgenticAlert plugin detects this section of the readme as signs of AI use, presumably because it can't tell the difference between an examination of AI usage in another repo and AI build instructions in this readme, I guess. I get why that happens, but it's annoying. You can check the live [Slopscan results for this repo](https://slopscore.ava.pet/repo/https%3A%2F%2Fgithub%2Ecom%2FLumKitty%2Fsorayuki%2Dteb%2Dbodge/master) if you wish.

If you think this is still at risk of having AI, honestly I get it; however you should also stop using Sorayuki 0.7.4.5 as any AI in this repo was inhereted from there! No AI was added by me

### I would like to know more about how the authorization for Twitch Enhanced Broadcast works:
[Here you go, enjoy](https://docs.aws.amazon.com/ivs/latest/LowLatencyUserGuide/multitrack-video-sw-integration.html)

### You sound very salty

I'm not normally like this, but I wrote this readme after having to deal with C++ for the first time in almost 30 years! I'm sure you can understand :3  
I'm also just tired of AI, of Twitch's bullshit (AI and otherwise), and of having to be constantly on guard investigating every repo I interact with for signs of AI. Getting flagged simply for writing out the results of my investigation in the interest of transparency kinda killed my motivation.  

## Original readme below:


# [Homepage / 主页](https://sorayuki.github.io/obs-multi-rtmp)

## 为什么首页是日语？ / Why is the homepage in Japanese?

因为最初是做给管人用的。

Because it's originally made for virtual Youtubers (VTubers).

# 声明 

近日发现百度贴吧有个叫 maggot 的用户在售卖此插件。咸鱼上也有，没得救了。 

本插件免费使用，作者不收取费用。 

举报之后百度贴吧找我要软件著作权证明，累不爱。 


# Announcement

This plugin is provided for free, without a fee. 

Recently a Baidu Tieba account 'maggot' is selling this plugin. Please, don't buy it.


# お知らせ

本プラグインは無償で提供されるものです。

最近、Baidu Tiebaに「maggot」というアカウント名のユーザーがこのプラグインを販売する行為をしています。

決して購入はしないでください。


# Donate

如果你觉得这个工具很有用想要捐赠，这里是链接。注意：这不是提需求的渠道。

このツールの開発に支援もとい投げ銭をしたいと思った方は以下のリンクからお願いします。(機能のリクエストは受け付けていません)

If you find this tool useful and want to doante, here is the link. (Please do not donate for feature requests.)

## [paypal / 贝宝](https://paypal.me/sorayuki0)

## alipay / 支付宝

![alipay](./docs/zhi.png) 

## wechat / 微信
![wechat](./docs/wechat.jpg)

## Build

This project uses obs-plugintemplate.   
Please refer to obs-plugintemplate to understand how it works.
