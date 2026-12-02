function(printHelp)

set(showHelp
[==[
Usage: cmake ../aria -Doption=VALUE


Defaults for the options are specified in brackets.

Configuration:
    make aria2Help   display this help and exits



Installation directories:
    --install-prefix=PREFIX         install architecture-independent files in PREFIX
                                [/usr/local]

By default, `make install' will install all the files in
`/usr/local/bin', `/usr/local/lib' etc.  You can specify
an installation prefix other than `/usr/local' using `--install-prefix',
for instance `--install-prefix=$HOME'.

For better control, use the options below.

These variables are provided by GNUInstallDirs CMake module.

Fine tuning of the installation directories:
    -DCMAKE_INSTALL_BINDIR=DIR          user executables
    -DCMAKE_INSTALL_SBINDIR=DIR         system admin executables
    -DCMAKE_INSTALL_LIBEXECDIR=DIR      program executables
    -DCMAKE_INSTALL_SYSCONFDIR=DIR      read-only single-machine data
    -DCMAKE_INSTALL_SHAREDDIR=DIR       modifiable architecture-independent data
    -DCMAKE_INSTALL_LOCALSTATEDIR=DIR   modifiable single-machine data
    -DCMAKE_INSTALL_LIBDIR=DIR          object code libraries
    -DCMAKE_INSTALL_INCLUDEDIR=DIR      C header files
    -DCMAKE_INSTALL_DATAROOTDIR=DIR     read-only arch.-independent data root
    -DCMAKE_INSTALL_DATADIR=DIR         read-only architecture-independent data
    -DCMAKE_INSTALL_INFODIR=DIR         info documentation
    -DCMAKE_INSTALL_LOCALEDIR=DIR       locale-dependent data
    -DCMAKE_INSTALL_MANDIR              man documentation
    -DCMAKE_INSTALL_DOCDIR              documentation root


Program names:
    -DOUTPUT_NAME=SUFFIX      name of the executable

System types:
    -Dtarget_system           define target platform to build the project


Optional Features:
    -Dssl           Disable ssl support. [default=TRUE]
    -Dbittorrent    Disable bittorrent support. [default=TRUE]
    -Dmetalink      Disable metalink support. [default=TRUE]
    -Dwebsocket     Disable websocket support. [default=TRUE]
    -Depoll         Disable epoll support. [default=TRUE]
    -Dlibaria2      Enable libaria2 support. [default=FALSE]
    -Dwerror        Enable werror support. [default=FALSE]
    
    -Denable_gnutls_system_crypto_policy
                    Enable gnutls system wide crypto policy

    -Dlibuv                  Use libuv. [default=TRUE]
    -Dappletls               Use appletls. [default=FALSE]
    -Dwintls                 Use wintls. [default=FALSE]
    -Dgnutls                 Use gnutls. [default=FALSE]
    -Dlibnettle              Use libnettle. [default=FALSE]
    -Dlibgmp                 Use libgmp. [default=FALSE]
    -Dlibgcrypt              Use libgcrypt. [default=FALSE]
    -Dopenssl                Use openssl. [default=TRUE]
    -Dsqlite3                Use sqlite3. [default=FALSE]
    -Dlibxml2                Use libxml2. [default=TRUE]
    -Dlibexpat               Use libexpat. [default=FALSE]
    -Dlibcares               Use libcares. [default=FALSE]
    -Dlibz                   Use libz. [default=TRUE]
    -Dtcmalloc               Use tcmalloc. [default=TRUE]
    -Djemalloc               Use jemalloc. [default=FALSE]
    -Dlibssh2                Use libssh2. [default=FALSE]
    -Dca_bundle=FILE         Use FILE as default CA bundle
    -Ddisk_cache=SIZE        Use SIZE as the default disk-cache size.
    -Dbashcompletiondir=DIR  Directory to install bash_completion file
    -DARIA2_STATIC           Use ARIA2_STATIC to build statically linked aria2 [default=FALSE]

Use these variables to override the choices made by `configure' or to help
it to find libraries and programs with nonstandard names/locations.

Report bugs to <https://github.com/aria2/aria2/issues>.
aria2 home page: <https://aria2.github.io/>.

]==])

message(${showHelp})

endfunction()


printHelp()