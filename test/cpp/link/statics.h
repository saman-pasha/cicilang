// static member functions whose addresses test/cpp/link/statics_helper.cpp (clang++) and statics_main.cpp (cicilang++) take
// and compare (1.6.150): an address is the member's symbol, no thunk of the unit's own
#ifndef STATICS_H
#define STATICS_H
struct T { static int tri(int k); static int quad(int k) { return k * 4; } };
namespace geo { struct U { static long twice(long v); }; }
int (*helper_ptr())(int);
long (*helper_twice())(long);
#endif
