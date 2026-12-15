#!/usr/bin/env python3
import argparse
import serial
import time

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", required=True)
    parser.add_argument("--address", type=lambda x: int(x, 0), default=0x0c)
    parser.add_argument("--data", type=lambda x: int(x, 0), default=0x3c)
    args = parser.parse_args()

    with serial.Serial(args.port, 115200, timeout=2) as ser:
        time.sleep(2)
        ser.reset_input_buffer()
        print(ser.readline().decode(errors="replace").strip())

        command = f"W {args.address:x} {args.data:x}\n"
        ser.write(command.encode())

        response = ser.readline().decode(errors="replace").strip()
        print("Board response:", response)

        if response != "OK":
            raise SystemExit("Host command failed")

if __name__ == "__main__":
    main()
