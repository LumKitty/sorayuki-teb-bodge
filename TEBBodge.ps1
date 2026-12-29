Param(
    [Parameter(Mandatory, Position=1)] [int]    $X
   ,[Parameter(Mandatory, Position=2)] [int]    $Y
   ,[Parameter(Mandatory, Position=3)] [int]    $FPS
   ,[Parameter(Mandatory, Position=4)] [string] $Key
   ,                                   [switch] $ShowAll
)

$JSON = @"
{
  "authentication": "$Key",
  "capabilities": {
    "cpu": {
      "logical_cores": 1,
      "name": "",
      "physical_cores": 1,
      "speed": 1797
    },
    "gaming_features": {
      "game_bar_enabled": false,
      "game_dvr_allowed": null,
      "game_dvr_bg_recording": null,
      "game_dvr_enabled": false,
      "game_mode_enabled": null,
      "hags_enabled": false
    },
    "gpu": [
      {
        "dedicated_video_memory": 107374182,
        "device_id": 8711,
        "driver_version": "3.3.0 NVIDIA 575.64.05",
        "model": "GeForce RTX 3080",
        "shared_system_memory": 0,
        "vendor_id": 4318
      }
    ],
    "system": {
      "arm": false,
      "armEmulation": false,
      "bits": 64,
      "build": 19044,
      "name": "Windows",
      "release": "21H2",
      "revision": "1288",
      "version": "10.0"
    }
  },
  "client": {
    "name": "obs-studio",
    "supported_codecs": [
      "h264",
      "av1",
      "h265"
    ],
    "version": "32.0.4"
  },
  "preferences": {
    "audio_channels": 2,
    "audio_fixed_buffering": false,
    "audio_max_buffering_ms": 960,
    "audio_samples_per_sec": 48000,
    "canvases": [
      {
        "canvas_height": $Y,
        "height": $Y,
        "canvas_width": $X,
        "width": $X,
        "framerate": {
          "denominator": 1,
          "numerator": $FPS
        }
      }
    ],
    "composition_gpu_index": 0,
    "maximum_aggregate_bitrate": null,
    "maximum_video_tracks": 1,
    "vod_track_audio": false
  },
  "schema_version": "2025-01-25",
  "service": "IVS"
}
"@

if ($ShowAll) { Write-Host $JSON }

$Result = Invoke-WebRequest -Method Post 'https://ingest.twitch.tv/api/v3/GetClientConfiguration' -Body $JSON -UseBasicParsing

if ($ShowAll) { Write-Host $Result }

$ResultJSON = ConvertFrom-Json $Result



$Settings = $ResultJSON.ingest_endpoints | where protocol -eq RTMP
$TempKey = $Settings.authentication
$TempURL = $Settings.url_template.Replace('{stream_key}','')

$Output = @"
{"key":"$TempKey","server":"$TempURL","use_auth":false}
"@

if ($ShowAll) { 
    Write-Host $Output
    Read-Host > $Null    
}

Write-Output $Output