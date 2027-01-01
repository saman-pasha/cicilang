#include <stdio.h>
#include <byteswap.h>
#include <endian.h>
#include <sys/types.h>
#include <pthread.h>
int main(void) { return bswap_16(1) != 256; }
