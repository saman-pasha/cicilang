#include "h1.h"
__attribute__((cold)) int mx;
#include "h1.h"
#include "h2.h"
int my COLD;
int main(void) { return h1x + mx + h1g(1) - 1; }
