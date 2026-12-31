import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  Component.onCompleted: {
    CalendarService.refreshSystemTimeInfo();
    CalendarService.loadSystemTimezones();
  }

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property var timeZoneOptions: {
    const all = CalendarService.allSystemTimezones || [];
    if (all.length > 0) {
      return all.map(tz => {
        const parts = tz.split("/");
        return { value: tz, label: parts[parts.length - 1].replace(/_/g, " ") };
      });
    }
    const cur = CalendarService.currentTimezone || "UTC";
    const parts = cur.split("/");
    return [{ value: cur, label: parts[parts.length - 1].replace(/_/g, " ") }];
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Date & Time"
      titleRole: "bodyLarge"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: dtFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      contentWidth: width
      contentHeight: dtCol.implicitHeight
      boundsBehavior: Flickable.StopAtBounds

      SmoothScroll {
        view: dtFlick
      }

      ColumnLayout {
        id: dtCol
        width: dtFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "schedule"
          title: "Date & Time"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "sync"
            title: "Automatic Date & Time"
            subtitle: CalendarService.ntpError.length > 0
              ? CalendarService.ntpError
              : "Keep the clock synced over the network (NTP)"
            subtitleColor: CalendarService.ntpError.length > 0 ? Theme.error : Theme.muted

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: CalendarService.ntpEnabled
              onToggled: nextVal => CalendarService.setNtpEnabled(nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "location_searching"
            title: "Automatic Time Zone"
            subtitle: "Detect time zone from your network location"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Config.calendarAutoTimezone
              onToggled: Config.toggle("calendarAutoTimezone")
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "public"
            title: "Time Zone"
            subtitle: CalendarService.timezoneError.length > 0
              ? CalendarService.timezoneError
              : (CalendarService.currentTimezone.length > 0 ? CalendarService.currentTimezone : "System default")
            subtitleColor: CalendarService.timezoneError.length > 0 ? Theme.error : Theme.muted
            enabled: !Config.calendarAutoTimezone
            opacity: Config.calendarAutoTimezone ? 0.45 : 1.0

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            Selector {
              winW: root.winW
              winH: root.winH
              value: CalendarService.currentTimezone
              options: root.timeZoneOptions
              onChanged: nextValue => CalendarService.setSystemTimezone(nextValue)
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Format"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "schedule"
            title: "Clock Format"
            subtitle: "Switch between 12-hour and 24-hour time"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "12h"
              rightText: "24h"
              checked: Config.clock24Hour
              onToggled: Config.toggle("clock24Hour")
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "date_range"
            title: "Date Format"
            subtitle: "Preview: " + CalendarService.formattedDate(CalendarService.now)

            Selector {
              winW: root.winW
              winH: root.winH
              value: Config.dateFormat
              options: CalendarService.dateFormatOptions
              onChanged: nextValue => Config.set("dateFormat", nextValue)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "timer"
            title: "Show Seconds"
            subtitle: "Display seconds next to the clock in Calendar"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Config.calendarShowSeconds
              onToggled: Config.toggle("calendarShowSeconds")
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "calendar_today"
          title: "Calendar"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "calendar_view_week"
            title: "Week Starts On"
            subtitle: "Choose the first day of the week in Calendar"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Sun"
              rightText: "Mon"
              checked: Config.calendarWeekStartMonday
              onToggled: Config.toggle("calendarWeekStartMonday")
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "format_list_numbered"
            title: "Show Week Numbers"
            subtitle: "Show ISO week numbers alongside the month grid"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Config.calendarShowWeekNumbers
              onToggled: Config.toggle("calendarShowWeekNumbers")
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "event"
            title: "Show Holidays"
            subtitle: "Highlight public holidays for your time zone (" + CalendarService.detectedHolidayCountry.toUpperCase() + ")"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Config.calendarShowHolidays
              onToggled: Config.toggle("calendarShowHolidays")
            }
          }
        }
      }
    }
  }
}
