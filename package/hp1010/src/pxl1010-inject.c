/*
 * HP LaserJet 1010/1012 PCL-XL compatibility shim.
 *
 * The 8-byte sequence and insertion point follow the published Foomatic
 * pxl1010 filter recipe. This program is intentionally a stream filter:
 * stdin is Ghostscript pxlmono output, stdout is the patched PCL-XL stream.
 */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const unsigned char magic[8] = {
    0xc2, 0x11, 0x20, 0x70, 0x68, 0xf8, 0x91, 0x46
};

int main(void)
{
    unsigned char *buf = NULL;
    size_t len = 0, cap = 65536;
    const char marker[] = "ENTER LANGUAGE";
    size_t i, insert_at = 0;
    int found = 0;

    buf = malloc(cap);
    if (!buf) return 1;

    /* The PCL-XL session header is at the beginning of the stream. */
    while (len < cap) {
        size_t n = fread(buf + len, 1, cap - len, stdin);
        len += n;
        if (n == 0) break;
        if (memmem(buf, len, marker, sizeof(marker) - 1)) {
            /* Match Foomatic's pattern: ENTER LANGUAGE line, next line,
             * then the first 'A' in the BeginSession operator. */
            for (i = 0; i + sizeof(marker) - 1 < len; ++i) {
                if (memcmp(buf + i, marker, sizeof(marker) - 1) == 0) {
                    size_t p = i;
                    int newlines = 0;
                    while (p < len && newlines < 2) {
                        if (buf[p++] == '\n') newlines++;
                    }
                    while (p < len && buf[p] != 'A') p++;
                    if (p < len) {
                        insert_at = p + 1;
                        found = 1;
                    }
                    break;
                }
            }
            break;
        }
    }

    if (!found) {
        fprintf(stderr, "pxl1010-inject: PCL-XL ENTER LANGUAGE header not found\n");
        free(buf);
        return 2;
    }

    if (fwrite(buf, 1, insert_at, stdout) != insert_at ||
        fwrite(magic, 1, sizeof(magic), stdout) != sizeof(magic) ||
        fwrite(buf + insert_at, 1, len - insert_at, stdout) != len - insert_at) {
        free(buf);
        return 3;
    }
    free(buf);

    {
        unsigned char chunk[16384];
        size_t n;
        while ((n = fread(chunk, 1, sizeof(chunk), stdin)) > 0) {
            if (fwrite(chunk, 1, n, stdout) != n) return 3;
        }
    }
    if (ferror(stdin) || fflush(stdout) != 0) return 4;
    return 0;
}
