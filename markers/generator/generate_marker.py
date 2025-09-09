#!/usr/bin/env python3

"""
HoloCrypt Marker Generator

This script generates AR markers for use with the HoloCrypt application.
"""

import qrcode
import argparse
import os
from PIL import Image

def generate_qr_marker(data, output_path):
    """Generate a QR code marker"""
    qr = qrcode.QRCode(
        version=1,
        error_correction=qrcode.constants.ERROR_CORRECT_L,
        box_size=10,
        border=4,
    )
    qr.add_data(data)
    qr.make(fit=True)
    
    img = qr.make_image(fill_color="black", back_color="white")
    img.save(output_path)
    print(f"QR marker saved to {output_path}")

def generate_image_marker(image_path, output_path):
    """Process an image to be used as a marker"""
    # For now, just copy the image
    img = Image.open(image_path)
    img.save(output_path)
    print(f"Image marker saved to {output_path}")

def main():
    parser = argparse.ArgumentParser(description="Generate AR markers for HoloCrypt")
    parser.add_argument("type", choices=["qr", "image"], help="Type of marker to generate")
    parser.add_argument("data", help="Data to encode in the marker")
    parser.add_argument("-o", "--output", default="marker.png", help="Output file path")
    
    args = parser.parse_args()
    
    if args.type == "qr":
        generate_qr_marker(args.data, args.output)
    elif args.type == "image":
        if os.path.exists(args.data):
            generate_image_marker(args.data, args.output)
        else:
            print("Error: Image file does not exist")
            return

if __name__ == "__main__":
    main()