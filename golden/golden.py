# golden.py：物體計數的整數版演算法（標準答案＋板上 baseline）

import numpy as np

W, H = 128, 128
N = W * H


def pack_rgb(rgb):
    """照片 → BRAM_IN 格式
    輸入 rgb：128×128×3，每格 (R, G, B)，0–255
    輸出 px ：128×128，每格 32 bit = [空｜R｜G｜B]
    """
    a = np.zeros((128,128),dtype=np.uint32)
    for i in range(128):
        for j in range(128):
            a[i][j]= (int(rgb[i][j][0])<<16|int(rgb[i][j][1])<<8|int(rgb[i][j][2]))
    return a

def gray(px):
    """① 灰階
    輸入 px：128×128，每格 32 bit = [空｜R｜G｜B]，拆成 4 格 byte，只用 R、G、B
    輸出 g ：128×128，(77R + 150G + 29B) >> 8，0–255
    """
    a= np.zeros((128,128),dtype=np.uint32)

    for i in range(128):
        for j in range(128):
            b=px[i][j]
            a[i][j]=((b>>16)*77+((b>>8)&0xFF)*150+(b&0xFF)*29)>>8
    return a
