#ifndef LKCLS_H
#define LKCLS_H
namespace lk { template<class T> struct results { T v; int format(int k) const { return v * k; } template<class U> int print(U u) const { return v + u; } }; typedef results<int> iresults; struct deep : results<long> { int clone() const { return 5; } }; using ideep = deep; }
#endif
