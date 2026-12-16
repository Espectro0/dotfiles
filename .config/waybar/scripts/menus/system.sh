#!/usr/bin/env bash
# System panel: CPU, temperatures, RAM, disk, top processes.
LOC="north west"; WIDTH=520
. "$(dirname "$0")/lib.sh"

temp() { for h in /sys/class/hwmon/hwmon*; do [ "$(cat "$h/name")" = "$1" ] && awk '{printf "%d°C", $1/1000}' "$h/${2:-temp1_input}" && return; done; echo "—"; }

cpu_model=$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo | sed 's/([^)]*)//g; s/ CPU//; s/  */ /g')
read -r _ a b c d e f g _ < /proc/stat; t1=$((a+b+c+d+e+f+g)); i1=$((d+e)); sleep 0.3
read -r _ a b c d e f g _ < /proc/stat; t2=$((a+b+c+d+e+f+g)); i2=$((d+e))
cpu=$(( 100 * ( (t2-t1) - (i2-i1) ) / (t2-t1) ))
freq=$(awk '{s+=$1;n++} END{printf "%.1f GHz", s/n/1000000}' /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null)
load=$(cut -d' ' -f1-3 /proc/loadavg)
mem=$(free -m | awk '/Mem:/{printf "%.1f / %.1f GB (%d%%)", $3/1024, $2/1024, $3*100/$2}')
swap=$(free -m | awk '/Swap:/{ if($2>0) printf "%.1f / %.1f GB", $3/1024, $2/1024; else print "—"}')
disk=$(df -h / | awk 'NR==2{printf "%s / %s (%s)", $3, $2, $5}')
up=$(uptime -p | sed 's/^up //')

bar() { awk -v p="$1" 'BEGIN{n=int(p*16/100); for(i=0;i<16;i++) s=s (i<n?"█":"░"); print s}'; }
memp=$(free | awk '/Mem:/{printf "%d", $3*100/$2}')
diskp=$(df / | awk 'NR==2{gsub("%","",$5); print $5}')
# Modo térmico y ventiladores (~/.local/bin/modo --raw: "modo perfil rpm_cpu rpm_gpu")
read -r modo perfil fcpu fgpu < <("$HOME/.local/bin/modo" --raw 2>/dev/null || echo "? ? ? ?")
modo_name() { case $1 in ahorro) echo "Power saver" ;; normal) echo "Balanced" ;; turbo) echo "Turbo" ;; *) echo "Custom" ;; esac; }

mesg="<b>$(esc "$cpu_model")</b>
$(h 'CPU ')  <span color='#cba6f7'>$(bar $cpu)</span> $cpu% · $freq
$(h 'RAM ')  <span color='#89b4fa'>$(bar $memp)</span> $mem
$(h 'SSD ')  <span color='#a6e3a1'>$(bar $diskp)</span> $disk
$(h "Temp")  CPU $(temp coretemp) · SSD $(temp nvme) · Board $(temp acpitz)
$(h 'Fans')  <b>$(modo_name "$modo")</b> ($perfil) · CPU $fcpu RPM · GPU $fgpu RPM
$(h 'Swap')  $swap    $(h 'Load') $load
$(h 'Uptime')  $up"

for m in ahorro normal turbo; do
    case $m in ahorro) i=󰌪; d="quiet · CPU saves power" ;; normal) i=󰾅; d="balanced" ;; turbo) i=󰓅; d="balanced-performance · CPU at full speed" ;; esac
    [ "$m" = "$modo" ] && s="Active · $d" || s="Click to activate · $d"
    row "$i" "$(modo_name "$m") mode" "$s" "modo:$m"
done

while read -r pid pcpu pmem comm; do
    row "󰘚" "$comm" "CPU $pcpu% · RAM $pmem% · PID $pid" ""
done < <(ps -eo pid=,pcpu=,pmem=,comm= --sort=-pcpu | head -5)
row "󰄪" "Open system monitor" "glances · CPU, RAM, disks, network, GPU" "glances"

act=$(pick "System" "$mesg") || exit 0
case "$act" in modo:*) exec "$HOME/.local/bin/modo" "${act#modo:}" ;; esac
[ "$act" = glances ] && setsid -f ghostty --gtk-single-instance=false --class=sys.monitor.glances -e glances >/dev/null 2>&1
