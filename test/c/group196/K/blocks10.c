// FLAGS: --target=arm64-apple-macos15
#if __has_feature(blocks)
#warning f
#endif
#if __has_extension(blocks)
#warning e
#endif
#ifdef __BLOCKS__
#warning B
#endif
int x;
