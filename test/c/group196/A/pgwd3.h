#define Z 4
#pragma clang final(Z)
#pragma clang restrict_expansion(Z, "only here")
int z = X + Z;
#undef Z
#define Z 5
#define Q 1
#pragma clang restrict_expansion(Q, "only here")
#pragma clang final(Q)
