// __has_c_attribute in C++ is no macro, for the driver gate (1.6.166): the program's own definition of it stands
#ifndef __has_c_attribute
#define __has_c_attribute(x) 7
#endif
int g = __has_c_attribute(zz);
int main() { return g - 7; }
