#!/bin/bash

################################################################################
# VM Health Check Script
# 
# Purpose: Monitor and diagnose virtual machine health by checking critical
#          system parameters such as CPU, memory, disk space, etc.
#
# Usage:   ./vm-health-check.sh [explain]
#          - No argument: Quick health status
#          - explain: Detailed health summary with recommendations
#
# Exit Codes:
#   0 - All systems healthy
#   1 - One or more warnings detected
#   2 - Critical issues detected
################################################################################

set -o pipefail

# Color codes for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Thresholds (configurable)
CPU_WARNING=70
CPU_CRITICAL=90
MEM_WARNING=80
MEM_CRITICAL=95
DISK_WARNING=80
DISK_CRITICAL=90
LOAD_WARNING=2.0
SWAP_WARNING=50

# Global status tracking
OVERALL_STATUS=0

################################################################################
# Helper Functions
################################################################################

# Print colored output
print_status() {
    local status=$1
    local message=$2
    
    case $status in
        OK)
            echo -e "${GREEN}[✓]${NC} $message"
            ;;
        WARNING)
            echo -e "${YELLOW}[⚠]${NC} $message"
            [[ $OVERALL_STATUS -lt 1 ]] && OVERALL_STATUS=1
            ;;
        CRITICAL)
            echo -e "${RED}[✗]${NC} $message"
            OVERALL_STATUS=2
            ;;
    esac
}

print_header() {
    echo -e "\n${BLUE}========== $1 ==========${NC}"
}

# Get the status indicator
get_status_indicator() {
    local value=$1
    local warning=$2
    local critical=$3
    
    if (( $(echo "$value >= $critical" | bc -l) )); then
        echo "CRITICAL"
    elif (( $(echo "$value >= $warning" | bc -l) )); then
        echo "WARNING"
    else
        echo "OK"
    fi
}

################################################################################
# System Health Check Functions
################################################################################

check_cpu() {
    print_header "CPU Usage"
    
    # Get CPU usage (average across all cores)
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1)
    
    if [[ -z "$cpu_usage" ]]; then
        cpu_usage=0
    fi
    
    local cpu_status=$(get_status_indicator "$cpu_usage" "$CPU_WARNING" "$CPU_CRITICAL")
    local cpu_message="CPU Usage: ${cpu_usage}%"
    
    print_status "$cpu_status" "$cpu_message"
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        echo "  Threshold: Warning at ${CPU_WARNING}%, Critical at ${CPU_CRITICAL}%"
        if [[ "$cpu_status" != "OK" ]]; then
            echo "  Recommendation: Investigate running processes with 'top' command"
        fi
    fi
}

check_memory() {
    print_header "Memory Usage"
    
    # Get memory information
    local mem_info=$(free | grep Mem)
    local mem_total=$(echo "$mem_info" | awk '{print $2}')
    local mem_used=$(echo "$mem_info" | awk '{print $3}')
    local mem_available=$(echo "$mem_info" | awk '{print $7}')
    
    # Calculate memory percentage
    local mem_percent=$((mem_used * 100 / mem_total))
    
    local mem_status=$(get_status_indicator "$mem_percent" "$MEM_WARNING" "$MEM_CRITICAL")
    local mem_message="Memory Usage: ${mem_percent}% (${mem_used}MB / ${mem_total}MB)"
    
    print_status "$mem_status" "$mem_message"
    
    # Check swap usage
    local swap_info=$(free | grep Swap)
    local swap_total=$(echo "$swap_info" | awk '{print $2}')
    local swap_used=$(echo "$swap_info" | awk '{print $3}')
    
    if [[ $swap_total -gt 0 ]]; then
        local swap_percent=$((swap_used * 100 / swap_total))
        local swap_status=$(get_status_indicator "$swap_percent" "$SWAP_WARNING" "95")
        local swap_message="Swap Usage: ${swap_percent}% (${swap_used}MB / ${swap_total}MB)"
        print_status "$swap_status" "$swap_message"
    else
        print_status "OK" "Swap: Not configured"
    fi
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        echo "  Memory Threshold: Warning at ${MEM_WARNING}%, Critical at ${MEM_CRITICAL}%"
        echo "  Available Memory: ${mem_available}MB"
        if [[ "$mem_status" != "OK" ]]; then
            echo "  Recommendation: Check for memory leaks or process memory consumption"
        fi
    fi
}

check_disk() {
    print_header "Disk Space"
    
    local disk_critical_found=0
    local disk_warning_found=0
    
    # Check all mounted filesystems
    df -h | tail -n +2 | while read line; do
        local filesystem=$(echo "$line" | awk '{print $1}')
        local used_percent=$(echo "$line" | awk '{print $5}' | sed 's/%//')
        local used=$(echo "$line" | awk '{print $3}')
        local total=$(echo "$line" | awk '{print $2}')
        local mount=$(echo "$line" | awk '{print $6}')
        
        local disk_status=$(get_status_indicator "$used_percent" "$DISK_WARNING" "$DISK_CRITICAL")
        local disk_message="$mount: ${used_percent}% (${used} / ${total})"
        
        print_status "$disk_status" "$disk_message"
    done
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        echo "  Disk Threshold: Warning at ${DISK_WARNING}%, Critical at ${DISK_CRITICAL}%"
        echo "  Recommendation: Monitor disk usage and plan capacity accordingly"
    fi
}

check_load() {
    print_header "System Load"
    
    # Get load average
    local load_avg=$(uptime | awk -F'load average:' '{print $2}')
    local load_1=$(echo "$load_avg" | awk -F',' '{print $1}' | xargs)
    
    local load_status=$(get_status_indicator "$load_1" "$LOAD_WARNING" "4.0")
    local load_message="Load Average: $load_avg"
    
    print_status "$load_status" "$load_message"
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        local cpu_count=$(nproc)
        echo "  CPU Cores: $cpu_count"
        echo "  Load Threshold: Warning at ${LOAD_WARNING}, Critical at 4.0"
        echo "  Recommendation: Load should ideally be <= number of CPU cores"
    fi
}

check_uptime() {
    print_header "System Uptime"
    
    local uptime_info=$(uptime -p 2>/dev/null || uptime | awk -F'up' '{print $2}' | awk -F',' '{print $1}')
    print_status "OK" "Uptime: $uptime_info"
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        local boot_time=$(stat -c %y /proc | cut -d' ' -f1-2)
        echo "  Last Boot: $(date -d "$(uptime -s)" 2>/dev/null || echo 'N/A')"
    fi
}

check_processes() {
    print_header "Process Information"
    
    local process_count=$(ps aux | wc -l)
    print_status "OK" "Total Processes: $process_count"
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        echo ""
        echo "  Top 5 CPU Consuming Processes:"
        ps aux --sort=-%cpu | head -n 6 | tail -n 5 | awk '{printf "    %-8s %-6s %s\n", $1, $3"%", $11}'
        
        echo ""
        echo "  Top 5 Memory Consuming Processes:"
        ps aux --sort=-%mem | head -n 6 | tail -n 5 | awk '{printf "    %-8s %-6s %s\n", $1, $4"%", $11}'
    fi
}

check_system_info() {
    print_header "System Information"
    
    local hostname=$(hostname)
    local kernel=$(uname -r)
    local os=$(cat /etc/os-release 2>/dev/null | grep "PRETTY_NAME" | cut -d'=' -f2 | tr -d '"')
    
    print_status "OK" "Hostname: $hostname"
    print_status "OK" "Kernel: $kernel"
    print_status "OK" "OS: ${os:-Unknown}"
}

print_summary() {
    print_header "Health Status Summary"
    
    case $OVERALL_STATUS in
        0)
            echo -e "${GREEN}✓ System is HEALTHY${NC}"
            ;;
        1)
            echo -e "${YELLOW}⚠ System has WARNINGS - Please review${NC}"
            ;;
        2)
            echo -e "${RED}✗ System has CRITICAL ISSUES - Immediate action required${NC}"
            ;;
    esac
}

################################################################################
# Main Execution
################################################################################

show_help() {
    cat << EOF
VM Health Check Script

Usage: $0 [OPTION]

Options:
    (no argument)   Quick health check with status summary
    explain         Detailed health analysis with recommendations
    --help          Show this help message

Exit Codes:
    0 - All systems healthy
    1 - One or more warnings detected
    2 - Critical issues detected

Examples:
    $0                  # Quick health check
    $0 explain          # Detailed analysis
    $0 --help           # Show help

EOF
}

main() {
    EXPLAIN_MODE=0
    
    # Parse command line arguments
    if [[ $# -gt 0 ]]; then
        case "$1" in
            explain)
                EXPLAIN_MODE=1
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    fi
    
    # Print header
    echo -e "${BLUE}╔══════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   VM Health Check Report             ║${NC}"
    echo -e "${BLUE}║   $(date '+%Y-%m-%d %H:%M:%S')                 ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"
    
    # Run all health checks
    check_system_info
    check_cpu
    check_memory
    check_disk
    check_load
    check_uptime
    check_processes
    
    # Print summary
    print_summary
    
    if [[ "$EXPLAIN_MODE" == "1" ]]; then
        echo ""
        echo -e "${BLUE}========== Recommendations ==========${NC}"
        echo "• Regularly monitor these metrics to identify trends"
        echo "• Set up automated alerting for critical thresholds"
        echo "• Plan capacity based on historical usage patterns"
        echo "• Keep systems updated with latest security patches"
    fi
    
    echo ""
    exit $OVERALL_STATUS
}

# Run main function
main "$@"
