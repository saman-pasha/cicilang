#ifndef ENUMHDR_H
#define ENUMHDR_H
enum {
  EH_A,
  EH_B,
#define EH_B EH_B
  EH_C = EH_A,
  EH_D = EH_B + 1
};
#endif
