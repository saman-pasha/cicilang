template <class T> struct T1 : T { template <class... A> T1(long, A... zz) : T{zz...} {} };
