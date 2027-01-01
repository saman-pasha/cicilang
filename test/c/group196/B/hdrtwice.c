// a header of the program read three times says its words three times, each run after its own includes (1.6.196)
#define TWN t1
#include "hdrtwice1.h"
#define TWN t2
#include "hdrtwice1.h"
int k = 'cd';
#include "hdrtwice2.h"
int main(void) { return !t1 + !t2 + !t3; }
