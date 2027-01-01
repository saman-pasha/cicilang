#include <stdlib.h>
#include "../../run/tvector.pl"
#include "../../run/literal.pl"
int main(void) {
  m := [int:double; 5: 1.25];
  return (int) len(m);
}
