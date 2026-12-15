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

    # Generate a header file
    Xeno::Util::write_text(
        File::Spec->catfile( $inc, 'xenodemo.h' ),
        <<~'HEADER'
        #ifndef XENODEMO_H
        #define XENODEMO_H
        #define XENODEMO_VERSION "1.0.0"
        static inline int xenodemo_add(int a, int b) {
            return a + b;
        }
        #endif
        HEADER
    );

    # Generate static archive or import library stub for linker flag discovery
    my $lib_name = 
        ( $ctx->is_windows && !$ctx->is_mingw ) ? 'xenodemo.lib' :
        ( $ctx->is_plat('cygwin') || $ctx->is_plat('msys') ) ? 'libxenodemo.dll.a' :
        'libxenodemo.a';
    Xeno::Util::write_bytes( File::Spec->catfile( $lib, $lib_name ), "!<arch>\n" );
};

on_load sub ($ctx) {
    $ctx->add_libs('xenodemo');
};

test sub ($ctx) {
    my $hdr = File::Spec->catfile( $ctx->stage_dir, 'include', 'xenodemo.h' );
    die "xenodemo.h missing in stage\n" unless -f $hdr;
};
