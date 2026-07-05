/* sprite.h — load an image file into a premultiplied top-down BGRA buffer, which
 * is exactly the pixel layout GDI's AlphaBlend and UpdateLayeredWindow want.
 *
 * Decodes any PNG/JPG/BMP via the vendored stb_image.h, nearest-neighbour scales it
 * to the requested w x h, and premultiplies alpha into the B/G/R channels. Returns a
 * malloc'd w*h*4 buffer (free it), or NULL if the path is empty/unreadable — callers
 * fall back to a procedural sprite so the demo always runs with zero assets.
 *
 * Define STB_IMAGE_IMPLEMENTATION in exactly ONE translation unit before including.
 */
#ifndef SPRITE_H
#define SPRITE_H
#include <stdlib.h>
#include "stb_image.h"

static unsigned char *load_sprite(const char *path, int w, int h) {
    if (!path || !*path) return NULL;
    int iw, ih, n;
    unsigned char *img = stbi_load(path, &iw, &ih, &n, 4);   /* straight RGBA, top-down */
    if (!img || iw < 1 || ih < 1) { if (img) stbi_image_free(img); return NULL; }

    unsigned char *out = (unsigned char *)malloc((size_t)w * h * 4);
    if (!out) { stbi_image_free(img); return NULL; }
    for (int y = 0; y < h; y++) {
        int sy = y * ih / h;                                 /* nearest-neighbour scale to w x h */
        for (int x = 0; x < w; x++) {
            int sx = x * iw / w;
            const unsigned char *s = img + ((size_t)sy * iw + sx) * 4;
            unsigned char *d = out + ((size_t)y * w + x) * 4;
            unsigned a = s[3];
            d[0] = (unsigned char)(s[2] * a / 255);          /* B (premultiplied) */
            d[1] = (unsigned char)(s[1] * a / 255);          /* G */
            d[2] = (unsigned char)(s[0] * a / 255);          /* R */
            d[3] = (unsigned char)a;                         /* A */
        }
    }
    stbi_image_free(img);
    return out;
}
#endif
