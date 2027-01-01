/* a library header, by -isystem, whose macro a feature flag decides (1.6.164; the driver gate): the store keeps its read under
   the build's flags */
#ifdef __AVX2__
#define FLAGV 2
#else
#define FLAGV 0
#endif
