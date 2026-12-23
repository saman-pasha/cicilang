#pragma clang diagnostic foo
#pragma clang diagnostic ignored "Wfoo"
#pragma clang diagnostic ignored "-Wfoo"
#pragma clang diagnostic pop
#pragma GCC diagnostic pop
#pragma clang diagnostic push foo
#pragma clang diagnostic ignored "-Wconstant-conversion" bar
#pragma clang diagnostic
#pragma clang diagnostic ignored "-Wall" "x"
#pragma clang diagnostic ignored "-W" "conversion"
#pragma GCC diagnostic ignored "-Wmaybe-uninitialized"
#pragma GCC diagnostic warning "-Wno-unused"
#pragma clang diagnostic ignored "-Rfoo"
#pragma clang foo
#pragma GCC foo
#pragma GCC diagnostic error "-Weverythin"
#pragma clang diagnostic push
int main(void) { return 0; }
