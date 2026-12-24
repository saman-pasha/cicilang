#define ONE 1
#if UN1
#elif ONE && UN2
#endif
#if defined X && UN3 > 2
#endif
#if ONE || UN4
#endif
#if !UN5 && (ONE ? 1 : UN6) && UN7 == 0
#endif
#ifdef UN8
#endif
int main(void) { return 0; }
