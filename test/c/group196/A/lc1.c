/* A cap that a library header leaves changed is its includer's, once where the header is guarded (1.6.196, pp_lib_pack/6) */
#include <stdio.h>
#include <lp.h>
struct mine { char c; int i; };
#pragma pack(pop)
#include <lg.h>
#include <lg.h>
#pragma pack(pop)
struct after { char c; int i; };
#include <lpush.h>
struct wn { char c; long l; };
#include <lpop.h>
struct wo { char c; long l; };
#include <lpush.h>
struct wp { char c; short l; };
#include <lpop.h>
int main(void) { printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof(struct in), sizeof(struct mine), sizeof(struct lg), sizeof(struct after), sizeof(struct wn), sizeof(struct wo), sizeof(struct wp)); return 0; }
