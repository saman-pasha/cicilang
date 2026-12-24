#include <stdio.h>
#include "mdef_pa.pl"
#include "mdef_pb.pl"
#include "mdef_pa.pl"
int ext = 4;
int proto(int x) { return x; }
int main(void) { printf("%d %d %d %d\n", aone(1), atwo(2), athree(3), proto(ext)); return 0; }
