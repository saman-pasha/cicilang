#pragma clang assume_nonnull
#pragma clang assume_nonnull foo
#pragma clang assume_nonnull end
#pragma clang assume_nonnull begin x
#pragma clang assume_nonnull begin
#include "pgwd4.h"
#pragma clang arc_cf_code_audited begin
#pragma clang arc_cf_code_audited end
#pragma clang unsafe_buffer_usage foo
#pragma clang unsafe_buffer_usage end
#pragma clang deprecated
#pragma clang deprecated(NONE)
#define X 1
#pragma clang deprecated(X, y)
#pragma clang deprecated(X
#pragma clang final X
int main(void) { return 0; }
