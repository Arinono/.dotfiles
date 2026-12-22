{
  params,
  pkgs,
  ...
}: let
  hwmonPath =
    if params.hostname == "viktor"
    then "/sys/class/hwmon/hwmon5/temp1_input"
    else if params.hostname == "urgot"
    then "/sys/class/hwmon/hwmon2/temp1_input"
    else "";
in {
  programs.waybar = {
    enable = true;
  };

  xdg.configFile.waybar-config = {
    target = "./waybar/config.jsonc";
    text = ''
      {
        "layer": "top",
        "position": "top",
        "spacing": 0,
        "reload-style-on-change": true,
        "modules-left": [
          "hyprland/workspaces"
        ],
        "modules-center": [
          "clock"
        ],
        "modules-right": [
          "pulseaudio",
          "bluetooth",
          "network",
          "cpu",
          "memory",
          "temperature",
          "battery",
          "power-profiles-daemon",
          "idle_inhibitor",
          "custom/term",
          "custom/lock",
          "custom/sleep"
        ],
        "hyprland/workspaces": {
          "format": "{name}: {icon}",
          "format-icons": {
            "active": "",
            "default": ""
          }
        },
        "clock": {
          "timezone": "Europe/Amsterdam",
          "tooltip-format": "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>",
          "format": "{:%d - %H:%M}"
        },
        "bluetooth": {
          "format": "󰂯",
          "format-disabled": "󰂲",
          "format-connected": "󰂱 {device_alias}",
          "format-connected-battery": "󰂱 {device_alias} (󰥉 {device_battery_percentage}%)",
          // "format-device-preference": [ "device1", "device2" ], // preference list deciding the displayed device
          "tooltip-format": "{controller_alias}\t{controller_address} ({status})\n\n{num_connections} connected",
          "tooltip-format-disabled": "bluetooth off",
          "tooltip-format-connected": "{controller_alias}\t{controller_address} ({status})\n\n{num_connections} connected\n\n{device_enumerate}",
          "tooltip-format-enumerate-connected": "{device_alias}\t{device_address}",
          "tooltip-format-enumerate-connected-battery": "{device_alias}\t{device_address}\t({device_battery_percentage}%)",
          "max-length": 35,
          "on-click": "${pkgs.overskride}/bin/overskride"
        },
        "network": {
          "format-wifi": "󰤢 ",
          "format-ethernet": "󰈀 ",
          "format-disconnected": "󰤠 ",
          "interval": 5,
          "tooltip": false,
          "on-click": "${pkgs.networkmanagerapplet}/bin/nm-connection-editor"
        },
        "cpu": {
          "interval": 1,
          "format": "  {usage:>2}%"
        },
        "memory": {
          "interval": 10,
          "format": "  {used:0.1f}G"
        },
        "pulseaudio": {
          "format": "{icon} {volume}%",
          "format-muted": "",
          "format-icons": {
            "default": ["", "", " "]
          },
          "on-click": "${pkgs.pavucontrol}/bin/pavucontrol"
        },
        "temperature": {
          "critical-threshold": 80,
          "warning-threshold": 50,
          "hwmon-path": "${hwmonPath}",
          "format": "{temperatureC}°C {icon}",
          "format-icons": [""]
        },
        "battery": {
          "states": {
              "good": 95,
              "warning": 30,
              "critical": 15
          },
          "events": {
            "on-discharging-warning": "notify-send -u normal 'Low Battery'",
            "on-discharging-critical": "notify-send -u critical 'Very Low Battery'"
          },
          "tooltip-format": "{timeTo}\nPower: {power}W",
          "format": "{capacity}% {icon}",
          "format-full": "{capacity}% {icon}",
          "format-charging": "{capacity}% ",
          "format-plugged": "{capacity}% ",
          "format-alt": "{time} {icon}",
          "format-icons": ["", "", "", "", ""]
        },
        "idle_inhibitor": {
          "format": "{icon}",
          "format-icons": {
            "activated": "",
            "deactivated": ""
          }
        },
        "power-profiles-daemon": {
          "format": "{icon}",
          "tooltip-format": "Power profile: {profile}",
          "tooltip": true,
          "format-icons": {
            "default": "",
            "performance": "",
            "balanced": "",
            "power-saver": ""
          }
        },
        "custom/lock": {
          "tooltip": false,
          "on-click": "sh -c '(sleep 0.5s; ${pkgs.hyprlock}/bin/hyprlock)' & disown",
          "format": ""
        },
        "custom/sleep": {
          "tooltip": false,
          "on-click": "sh -c '(sleep 0.5s; systemctl suspend)'",
          "format": "🛏"
        },
        "custom/term": {
          "tooltip": false,
          "on-click": "sh -c 'ghostty'",
          "format": "💻"
        }
      }
    '';
  };

  xdg.configFile.waybar-style = {
    target = "./waybar/style.css";
    text = ''
      * {
          font-family: "MesloLGS Nerd Font", "Noto Color Emoji", monospace;
          font-size: 16px;
          min-height: 0;
        }

        #waybar {
          background: transparent;
          color: #c6d0f5;
          margin: 0;
          border-radius: 7px;
        }

        .modules-right {
          background-color: #101010;
          border-radius: 7px;
          margin: 5px 1rem 5px 0;
        }

        #workspaces {
          border-radius: 7px;
          margin: 5px 0 5px 1rem;
          background: #101010;
        }

        #workspaces button {
          color: #babbf1;
          border-radius: 5px;
          margin: 0;
          padding: 0.35rem .75rem .35rem .35rem;
        }

        #workspaces button.active {
          color: #99d1db;
          border-radius: 5px;
        }

        #workspaces button:hover {
          color: #85c1dc;
          border-radius: 5px;
        }

        #clock {
          background-color: #101010;
          border-radius: 7px;
          color: #8caaee;
          margin: 5px 0;
          padding: 0.5rem 1rem;
        }

        #backlight,
        #battery,
        #pulseaudio,
        #network,
        #bluetooth,
        #cpu,
        #memory,
        #temperature,
        #idle_inhibitor,
        #power-profiles-daemon,
        #custom-lock,
        #custom-sleep,
        #custom-term,
        #custom-power {
          background-color: transparent;
          padding: 0.5rem 0.75rem;
          margin: 0;
        }

        #idle_inhibitor {
          font-size: 16px;
          min-width: 16px;
          padding: 0.25rem 0.75rem;
        }

        #battery {
          color: #a6d189;
        }

        #battery.charging {
          color: #a6d189;
        }

        #battery.warning:not(.charging) {
          color: #e78284;
        }

        #backlight {
          color: #e5c890;
        }

        #pulseaudio {
          color: #ea999c;
        }

        #custom-lock,
        #custom-sleep,
        #custom-term,
        #idle_inhibitor.activated,
        #power-profiles-daemon,
        #power-profiles-daemon.balanced {
          color: #babbf1;
        }

        #power-profiles-daemon.performance {
          color: #ea999c;
        }

        #power-profiles-daemon.power-saver {
          color: #a6d189;
        }

        #custom-power {
          margin-right: 1rem;
          color: #e78284;
        }

        #temperature {
          color: #a6d189;
        }

        #temperature.warning {
          color: #f0932b;
        }

        #temperature.critical {
          color: #eb4d4b;
        }
    '';
  };
}
