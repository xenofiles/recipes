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

    Xeno::Util::write_text(
        File::Spec->catfile( $inc, 'tinymath.h' ),
        "#ifndef TINYMATH_H\n#define TINYMATH_H\nint tinymath_add(int a, int b) { return a + b; }\n#endif\n"
    );

    # Create both static archive and Cygwin import library names to satisfy ld -ltinymath
    Xeno::Util::write_bytes( File::Spec->catfile( $lib, 'libtinymath.a' ),     "!<arch>\n" );
    Xeno::Util::write_bytes( File::Spec->catfile( $lib, 'libtinymath.dll.a' ), "!<arch>\n" );
};

on_load sub ($ctx) {
    $ctx->add_libs('xenodemo');
};

test sub ($ctx) {
    my $hdr = File::Spec->catfile( $ctx->stage_dir, 'include', 'xenodemo.h' );
    die "xenodemo.h missing in stage\n" unless -f $hdr;
};
