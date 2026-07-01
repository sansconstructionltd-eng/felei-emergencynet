#!/usr/bin/env python3
import time
import os
import sys
import logging

# Configure system logs
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("/var/log/felei-ups.log"),
        logging.StreamHandler(sys.stdout)
    ]
)

try:
    import smbus2 as smbus
except ImportError:
    try:
        import smbus
    except ImportError:
        logging.error("Required libraries 'smbus' or 'smbus2' not found. Please run: apt-get install python3-smbus")
        sys.exit(1)

# I2C configurations
I2C_BUS = 1
# Default I2C Addresses:
# 0x42: Waveshare UPS HAT (B) using INA219
# 0x36: MAX17043 Fuel Gauge used in alternative boards
WAVESHARE_INA219_ADDR = 0x42
MAX17043_ADDR = 0x36

# INA219 Register mapping
REG_BUS_VOLTAGE = 0x02
REG_CURRENT = 0x04

# MAX17043 Register mapping
REG_VCELL = 0x02
REG_SOC = 0x04 # State of Charge (Percentage)

def read_ina219(bus, addr):
    """Reads voltage and computes battery percentage from Waveshare INA219."""
    # Read Bus Voltage (Register 2)
    val = bus.read_word_data(addr, REG_BUS_VOLTAGE)
    # Swap bytes (I2C sends MSB first, SMBus reads LSB first)
    val = ((val & 0xFF) << 8) | (val >> 8)
    
    # Shift right 3 bits (voltage value is in bits D13-D3)
    val = (val >> 3) * 4 # 4mV per LSB
    voltage = val * 0.001
    
    # Calculate approximate percentage (3.2V is depleted, 4.2V is fully charged)
    capacity = ((voltage - 3.2) / (4.2 - 3.2)) * 100
    capacity = max(0.0, min(100.0, capacity))
    
    # Read Current (Register 4)
    raw_current = bus.read_word_data(addr, REG_CURRENT)
    raw_current = ((raw_current & 0xFF) << 8) | (raw_current >> 8)
    # Handle negative current (signed 16-bit)
    if raw_current > 32767:
        raw_current -= 65536
    current_ma = raw_current * 0.1 # Scaling factor depending on calibration
    
    return voltage, capacity, current_ma

def read_max17043(bus, addr):
    """Reads metrics from MAX17043 fuel gauge."""
    # Read Voltage (Register 2)
    val = bus.read_word_data(addr, REG_VCELL)
    val = ((val & 0xFF) << 8) | (val >> 8)
    voltage = (val >> 4) * 0.00125
    
    # Read SOC percentage (Register 4)
    soc_val = bus.read_word_data(addr, REG_SOC)
    soc_val = ((soc_val & 0xFF) << 8) | (soc_val >> 8)
    capacity = (soc_val >> 8) + (soc_val & 0xFF) / 256.0
    
    return voltage, capacity, 0.0 # MAX17043 does not measure current natively

def get_telemetry():
    bus = smbus.SMBus(I2C_BUS)
    try:
        # 1. Attempt INA219 (Waveshare) Read
        try:
            voltage, capacity, current = read_ina219(bus, WAVESHARE_INA219_ADDR)
            return "INA219", voltage, capacity, current
        except IOError:
            pass
            
        # 2. Attempt MAX17043 Read
        try:
            voltage, capacity, current = read_max17043(bus, MAX17043_ADDR)
            return "MAX17043", voltage, capacity, current
        except IOError:
            pass
            
        raise RuntimeError("No compatible UPS HAT detected on I2C address 0x42 or 0x36.")
    finally:
        bus.close()

def main():
    logging.info("Felei EmergencyNet Battery Daemon Started.")
    critical_threshold = 5.0 # Shutdown at 5% capacity to protect database integrity
    
    while True:
        try:
            chip, voltage, capacity, current = get_telemetry()
            logging.info(f"UPS Chip: {chip} | Voltage: {voltage:.2f}V | Capacity: {capacity:.1f}% | Current: {current:.1f}mA")
            
            # Critical low voltage check
            if capacity <= critical_threshold:
                logging.critical(f"Battery depleted ({capacity:.1f}%). Triggering emergency safety shutdown!")
                time.sleep(2)
                os.system("shutdown -h now")
                sys.exit(0)
                
        except Exception as e:
            logging.error(f"Telemetry Read Error: {e}")
            
        time.sleep(30)

if __name__ == "__main__":
    main()
