#!/usr/bin/env python3

import struct
import time
import socket


CAT062 = 62

UDP_IP = "127.0.0.1"
UDP_PORT = 30001


# =====================================================
# FSPEC
# CAT062 v1.21
#
# FRN1  I062/010
# FRN3  I062/015
# FRN6  I062/100
# FRN12 I062/040
# =====================================================

def build_fspec(frns):

    max_frn = max(frns)

    result = []
    frn_base = 1

    while frn_base <= max_frn:

        value = 0

        for bit in range(7):

            frn = frn_base + bit

            if frn in frns:
                value |= (1 << (7-bit))

        frn_base += 7

        if frn_base <= max_frn:
            value |= 0x01

        result.append(value)

    return bytes(result)



# =====================================================
# I062 Items
# =====================================================

# FRN1 I062/010

def encode_I062_010():

    SAC = 1
    SIC = 20

    return bytes([
        SAC,
        SIC
    ])



# FRN3 I062/015

def encode_I062_015():

    return bytes([
        1
    ])



# FRN6 I062/100 Cartesian position

def encode_I062_100(x_nm, y_nm):

    x = int(x_nm * 128)
    y = int(y_nm * 128)


    def signed24(v):

        if v < 0:
            v = (1 << 24) + v

        return bytes([
            (v >> 16) & 0xff,
            (v >> 8) & 0xff,
            v & 0xff
        ])


    return signed24(x) + signed24(y)



# FRN12 I062/040 Track Number

def encode_I062_040(track):

    value = track & 0x0fff

    return bytes([
        (value >> 8) & 0xff,
        value & 0xff
    ])



# =====================================================
# Build CAT062 packet
# =====================================================

def build_cat062(track):


    frns = [
        1,
        3,
        6,
        12
    ]


    fspec = build_fspec(frns)


    data = bytearray()


    # FRN order

    data += encode_I062_010()

    data += encode_I062_015()


    data += encode_I062_100(
        track["x"],
        track["y"]
    )


    data += encode_I062_040(
        track["id"]
    )


    length = (
        1 +
        2 +
        len(fspec) +
        len(data)
    )


    packet = bytearray()


    packet.append(CAT062)


    packet += struct.pack(
        ">H",
        length
    )


    packet += fspec

    packet += data


    return bytes(packet)



# =====================================================
# Three flight simulator
# =====================================================

def simulate(seconds):


    flights = [

        {
            "id": 101,
            "x": -20,
            "y": 30,
            "vx": 1.2,
            "vy": 0.5
        },

        {
            "id": 205,
            "x": 10,
            "y": -15,
            "vx": 0.8,
            "vy": 1.1
        },

        {
            "id": 310,
            "x": 40,
            "y": 20,
            "vx": -0.6,
            "vy": 0.9
        }

    ]


    sock = socket.socket(
        socket.AF_INET,
        socket.SOCK_DGRAM
    )


    start = time.time()

    counter = 0


    with open(
        "cat062_3flights.bin",
        "wb"
    ) as dump:


        while time.time() - start < seconds:


            for flight in flights:


                packet = build_cat062(
                    flight
                )


                # UDP transmit

                sock.sendto(
                    packet,
                    (
                        UDP_IP,
                        UDP_PORT
                    )
                )


                dump.write(packet)


                print(
                    f"TX Flight {flight['id']}: "
                    f"{packet.hex(' ')}"
                )


                # update position

                flight["x"] += flight["vx"]

                flight["y"] += flight["vy"]



            counter += 1

            time.sleep(1)



    sock.close()



if __name__ == "__main__":

    simulate(10)