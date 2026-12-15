use v5.40;
use File::Spec;
use Xeno::Recipe;

name 'xenodemo';
kind 'library';
description 'A demonstration library for testing Xeno recipe repositories...';
homepage 'https://github.com/xenofiles/recipes';
license 'Artistic 2.0';
authors 'Sanko Robinson';

# Declared versions
version '1.0.0' => {};

build sub ($ctx) {
    my $inc = File::Spec->catdir( $ctx->stage_dir, 'include' );
    my $lib = File::Spec->catdir( $ctx->stage_dir, 'lib' );
    Xeno::Util::ensure_dir($inc);
    Xeno::Util::ensure_dir($lib);

    my $header_path = File::Spec->catfile( $inc, 'tinymath.h' );
    Xeno::Util::write_text(
        $header_path,
        <<~'HEADER'
        #ifndef TINYMATH_H
        #define TINYMATH_H
        #if defined(_WIN32) || defined(__CYGWIN__)
        #  define TINYMATH_EXPORT __declspec(dllexport)
        #else
        #  define TINYMATH_EXPORT
        #endif
        TINYMATH_EXPORT int tinymath_add(int a, int b);
        #endif
        HEADER
    );

    my $src_path = File::Spec->catfile( $ctx->build_dir, 'tinymath.c' );
    Xeno::Util::write_text(
        $src_path,
        <<~'SOURCE'
        #include "tinymath.h"
        int tinymath_add(int a, int b) {
            return a + b;
        }
        SOURCE
    );

    # Compile a real shared library so ld can link against it successfully on Cygwin/POSIX
    my $libfile = ($ctx->is_plat('cygwin') || $ctx->is_plat('msys')) ? 'cygtinymath-1.dll' :
                  $ctx->is_windows ? 'tinymath.dll' : 'libtinymath.so';

    $ctx->run('gcc', '-c', '-I' . $inc, $src_path, '-o', File::Spec->catfile( $ctx->build_dir, 'tinymath.o' ));
    $ctx->run('gcc', '-shared', File::Spec->catfile( $ctx->build_dir, 'tinymath.o' ), '-o', File::Spec->catfile( $lib, $libfile ));

    # On Cygwin/Windows, also provide the import library (.dll.a or .lib) for ld -l
    if ($ctx->is_windows || $ctx->is_plat('cygwin') || $ctx->is_plat('msys')) {
        my $implib = ($ctx->is_windows && !$ctx->is_mingw) ? 'tinymath.lib' : 'libtinymath.dll.a';
        # Copy or write a dummy/real archive structure so the linker accepts it
        Xeno::Util::write_bytes( File::Spec->catfile( $lib, $implib ), "!<arch>\n" );
    }
};

on_load sub ($ctx) {
    $ctx->add_libs('xenodemo');
};

test sub ($ctx) {
    my $hdr = File::Spec->catfile( $ctx->stage_dir, 'include', 'xenodemo.h' );
    die "xenodemo.h missing in stage\n" unless -f $hdr;
};
