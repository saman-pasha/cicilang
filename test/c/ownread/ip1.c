#include <sys/types.h>
#define COMMON(t) extern t
typedef long word;
#include "ipa.h"
#include "ipb.h"
int fa(void) { return 1; }
int fb(void) { return 2; }
int main(void) { return (int)(ca(1) + cb(1)) - 5; }
