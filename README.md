# VM Health Check

A comprehensive bash script to monitor and diagnose virtual machine health by checking critical system parameters.

## Features

- **CPU Usage**: Monitors CPU utilization
- **Memory Usage**: Tracks RAM consumption and availability
- **Disk Space**: Checks disk usage across all mounted filesystems
- **System Load**: Displays system load averages
- **Running Processes**: Shows number of running processes
- **Uptime**: Displays system uptime
- **Detailed Explanation**: Use the `explain` argument for comprehensive health analysis

## Usage

### Basic Health Check
```bash
./vm-health-check.sh
```

### Detailed Health Summary
```bash
./vm-health-check.sh explain
```

## Requirements

- Bash 4.0+
- Standard Linux utilities: `top`, `free`, `df`, `uptime`, `ps`
- Root or sudo access recommended for comprehensive CPU metrics

## Output

The script provides:
- Quick health status with color-coded indicators
- Individual metric assessments (OK, WARNING, CRITICAL)
- Detailed explanations when `explain` argument is provided

## System Parameters Monitored

1. **CPU Usage**: Current CPU utilization percentage
2. **Memory**: Used vs available RAM with percentage
3. **Disk Space**: Used vs available disk space on all partitions
4. **System Load**: Current, 5-minute, and 15-minute load averages
5. **Swap Usage**: Swap memory utilization
6. **Process Count**: Total running processes

## Exit Codes

- `0`: All systems healthy
- `1`: One or more warnings detected
- `2`: Critical issues detected

## License

MIT
