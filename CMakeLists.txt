cmake_minimum_required(VERSION 3.28 FATAL_ERROR)

project(aria2 VERSION 1.37.0 LANGUAGES CXX C)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_C_STANDARD 11)

set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_C_STANDARD_REQUIRED ON)

set(CMAKE_CXX_EXTENSIONS ON)  # AC_USE_SYSTEM_EXTENSIONS
set(CMAKE_INCLUDE_CURRENT_DIR TRUE)  # adds both current SOURCE and BINARY dirs into inlude_directories property
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

include(Helpers)
include(FindPkgConfig)
include(CheckCXXSourceCompiles)
include(CheckLibraryExists)
include(CheckIncludeFiles)
include(CheckIncludeFile)
include(CheckLibraryExists)
include(CheckCSourceCompiles)
include(CheckSymbolExists)
include(CheckCXXSymbolExists)
include(CheckTypeSize)
include(CheckCSourceCompiles)
include(CheckStructHasMember)
include(CheckFunctionExists)

if(EXISTS ${PROJECT_SOURCE_DIR}/src/config.h)
    file(REMOVE ${PROJECT_SOURCE_DIR}/src/config.h)
endif()

if(EXISTS ${PROJECT_SOURCE_DIR}/deps/wslay/lib/includes/config.h)
    file(REMOVE ${PROJECT_SOURCE_DIR}/deps/wslay/lib/includes/config.h)
endif()

writeToConfigFile(PACKAGE "\"${PROJECT_NAME}\"" "Name of the package" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(PACKAGE_BUGREPORT "\"https://github.com/aria2/aria2/issues\"" "Define to the address where bug reports for this package should be sent" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(PACKAGE_NAME "\"${PROJECT_NAME}\"" "Define to the full name of this package" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(PACKAGE_STRING "\"${PROJECT_NAME} ${PROJECT_VERSION}\"" "Define to the full name and version of this package" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(PACKAGE_TARNAME "\"${PROJECT_NAME}\"" "Define to the one symbol short name of this package" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(PACKAGE_URL "\"https://aria2.github.io/\"" "Define to the home page for this package" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(PACKAGE_VERSION "\"${PROJECT_VERSION}\"" "Define to the version of this package" "${PROJECT_SOURCE_DIR}/src")

set(EXTRACFLAGS)
set(EXTRACXXFLAGS)
set(EXTRACPPFLAGS)
set(EXTRALDFLAGS)
set(EXTRALIBS)

if(MSVC) # check if the host is about to run in windows with mingw compiler
    set(win_build TRUE)
    set(EXTRALIBS " -lws2_32 -lwsock32 -lgdi32 -lwinmm -liphlpapi -lpsapi ${EXTRALIBS}")

    # Define _POSIX_C_SOURCE to 1. This makes {asc,local}time_r
    # available from <time.h> even without (un)helpful interference
    # from <pthread.h>, and also defines __USE_MINGW_ANSI_STDIO.
    string(APPEND EXTRACPPFLAGS " -D_POSIX_C_SOURCE=1")

    # Build with ASLR (dynamicbase) and NX compatibility (nxcompat)
    # Enable pie once upstream/binutils gets fixed to produce correct
    # binaries with it.
    string(APPEND EXTRALDFLAGS " -Wl,--dynamicbase -Wl,--nxcompat")
endif()

writeToConfigFile(BUILD "\"${CMAKE_BUILD_TYPE}\"" "Define build-type" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(HOST "\"${CMAKE_HOST_SYSTEM_NAME}\"" "Define host-type" "${PROJECT_SOURCE_DIR}/src")
writeToConfigFile(TARGET "\"${CMAKE_SYSTEM_NAME}\"" "Define target-type" "${PROJECT_SOURCE_DIR}/src")

add_compile_definitions(HAVE_CONFIG_H=1)

option(libuv "" TRUE)
option(appletls "" FALSE)
option(wintls "" FALSE)
option(gnutls "" FALSE)
option(libnettle "" FALSE)
option(libgmp "" FALSE)
option(libgcrypt "" FALSE)
option(openssl "" TRUE)
option(sqlite3 "" FALSE)
option(libxml2 "" TRUE)
option(libexpat "" FALSE)
option(libcares "" FALSE)
option(libz "" TRUE)
option(tcmalloc "" TRUE)
option(jemalloc "" FALSE)
option(libssh2 "" FALSE)

option(buildTests "" FALSE)
option(BUILD_SHARED_LIBS "" TRUE)

option(ssl "" TRUE)
option(bittorrent "" FALSE)
option(metalink "" TRUE)
option(websocket "" TRUE)
option(epoll "" TRUE)
option(libaria2 "" FALSE)
option(werror "" FALSE)
option(doc "" TRUE)

set(ca_bundle "0" CACHE FILEPATH "Set the path for the CA certificate")  # -Dca_bundle=path/to/cacert.crt file
writeToConfigFile(CA_BUNDLE ${ca_bundle} "Define to choose default CA bundle." "${PROJECT_SOURCE_DIR}/src")

set(disk_cache "0" CACHE STRING "Use SIZE as the default disk-cache size")  # -Ddisk_cache=32
writeToConfigFile(DEFAULT_DISK_CACHE ${disk_cache} "Define to choose default disk-cache size" "${PROJECT_SOURCE_DIR}/src")

set(target_system "" CACHE STRING "Set the name for target platform to build the project") # -Dtarget_system=Windows/Linux/Darwin (for macOS)
if(target_system)
    set(CMAKE_SYSTEM_NAME ${target_system})
endif()

set(bashcompletiondir "0" CACHE PATH "Directory to install bash_completion file")  #-Dbashcompletiondir=/home/user/
if(NOT bashcompletiondir)
    set(bashcompletiondir "${CMAKE_INSTALL_DOCDIR}/bash_completion")  # evaluates to: share/doc/test/bash_completion
endif()

option(ARIA2_STATIC "Set 'yes' to build a statically linked aria2" FALSE)

# not necessary, since we are using the "enable_gnutls_system_crypto_policy" option
#option(gnutls-system-crypto-policy "--enable-gnutls-system-crypto-policy, Enable gnutls system wide crypto policy")

option(enable_gnutls_system_crypto_policy "Define to 1 if using gnutls system wide crypto policy" FALSE)
if(enable_gnutls_system_crypto_policy)
    writeToConfigFile(USE_GNUTLS_SYSTEM_CRYPTO_POLICY 1 "Define to 1 if using gnutls system wide crypto policy" "${PROJECT_SOURCE_DIR}/src")
endif()

if(NOT CMAKE_AR)
	message(FATAL_ERROR "ar is not found in the system.")
endif()

find_program(SPHINXBUILD sphinx-build)  # sudo apt-get install sphinx
if(SPHINXBUILD)
    message(STATUS "Found Sphinx: ${SPHINXBUILD}")
    set(HAVE_SPHINXBUILD TRUE CACHE BOOL "sphinx-build was found" FORCE)
else()
    message(WARNING "sphinx-build program not found. Install it with: sudo apt-get install sphinx")
endif()

find_program(RST2HTML NAMES rst2html rst2html.py)  # sudo pip install rst2html
if(RST2HTML)
    message(STATUS "Found Sphinx: ${RST2HTML}")
    set(HAVE_RST2HTML TRUE CACHE BOOL "rst2html was found" FORCE)
else()
    message(STATUS "Sphinx not found")
    message(WARNING "rst2html program was not found. Install it with: sudo pip install rst2html")
endif()

if(PKG_CONFIG_FOUND)
    if(${PKG_CONFIG_VERSION_STRING} VERSION_LESS 0.20)
        message(FATAL_ERROR "The current version of the pkg-config (${PKG_CONFIG_VERSION_STRING}) is less than 0.20. Try upgrade it first")
    endif()
    message("pkg-config found with version ${PKG_CONFIG_VERSION_STRING}")
else()
    message(FATAL_ERROR "Cannot find pkg-config tool. Try installing it first")
endif()

message("Whether the C++ compiler supports nullptr")
set(nullptrTest
    [==[
        #include <iostream>

        int main() {
            int *a = nullptr;
            return 0;
        }
    ]==]
)
check_cxx_source_compiles("${nullptrTest}" SUPPORTS_NULLPTR)
if(SUPPORTS_NULLPTR)
    message("C++ compiler supports nullptr keyword")
else()
    message(FATAL_ERROR "C++ compiler does not understand nullptr, perhaps C++ compiler is too old. Try again with new one (gcc >= 4.8.3 or clang >= 3.4)")
endif()

message("Checking whether C++ compiler supports 'override' keyword")
set(overrideTest
    [==[
        #include <iostream>

        struct Base {
            virtual void f() = 0;
        };

        struct Derived : Base {
            virtual void f() override {}
        };

        int main() {
            Derived x;
            int a = 77;  // to make sure that it goes beyond the Derived x; line
            return 0;
        }
    ]==]
)

check_cxx_source_compiles("${overrideTest}" SUPPORTS_OVERRIDE)
if(SUPPORTS_OVERRIDE)
    writeToConfigFile(CXX11_OVERRIDE "override" "Define `override` keyword if the compiler supports it" "${PROJECT_SOURCE_DIR}/src")
endif()


if(ARIA2_STATIC)
    # check whether the platform is i686 or mingw
	if(MINGW AND CMAKE_SIZEOF_VOID_P EQUAL 4) # TODOm: equal to i686*mingw => searches for a 32-bit MinGW target - replaces i686*mingw from configure.ac file
        string(APPEND EXTRACPPFLAGS " -D_USE_32BIT_TIME_T")
    endif()

    # set the pkg-config to produce static link libraries
    string(APPEND ${PKG_CONFIG_ARGN} " --static")
else()
    set(ARIA2_STATIC FALSE)
endif()

pkg_check_modules(CPPUNIT "cppunit >= 1.10.2")
if(NOT CPPUNIT_FOUND)
    message(WARNING "The cppunit package not found. Try install it first")
endif()

set(have_zlib FALSE)
if(libz)
    pkg_check_modules(ZLIB "zlib >= 1.2.3")
    if(NOT ZLIB_FOUND)
        message(WARNING "Couldn't find zlib.pc file. Try checking if the zlib.h exists")
        set(save_LIBS "${CMAKE_REQUIRED_LIBRARIES}")
        set(CMAKE_REQUIRED_LIBRARIES "z ${CMAKE_REQUIRED_LIBRARIES}")
        check_symbol_exists(zlibVersion "zlib.h" ZLIB_SYMBOL_EXISTS)
        if(ZLIB_SYMBOL_EXISTS)
            set(have_zlib TRUE)
            message("The zlib.h header found")
            writeToConfigFile(HAVE_ZLIB 1 "Define to 1 if you have zlib." "${PROJECT_SOURCE_DIR}/src")
        else()
            message(WARNING "ARIA2_DEP_NOT_MET(libz)")
        endif()
        set(CMAKE_REQUIRED_LIBRARIES "${save_LIBS}")
    endif()

    if(ZLIB_FOUND)
        set(have_zlib TRUE)
        writeToConfigFile(HAVE_ZLIB 1 "Define to 1 if you have zlib" "${PROJECT_SOURCE_DIR}/src")

        set(save_LIBS "${CMAKE_REQUIRED_LIBRARIES}")
        set(CMAKE_REQUIRED_LIBRARIES "${ZLIB_LIBRARIES} ${CMAKE_REQUIRED_LIBRARIES}")

        check_symbol_exists(gzbuffer "zlib.h" GZBUFFER_SYMBOL_EXISTS)
        if(GZBUFFER_SYMBOL_EXISTS)
            message("The gzbuffer found")
            writeToConfigFile(HAVE_GZBUFFER 1 "Define to 1 if you have the `gzbuffer' function." "${PROJECT_SOURCE_DIR}/src")
        endif()

        check_symbol_exists(gzsetparams "zlib.h" GZSETPARAMS_SYMBOL_EXISTS)
        if(GZSETPARAMS_SYMBOL_EXISTS)
            message("The gzsetparams found")
            writeToConfigFile(HAVE_GZSETPARAMS 1 "Defind to 1 if you have the `gzsetparams' function" "${PROJECT_SOURCE_DIR}/src")
        endif()

        set(CMAKE_REQUIRED_LIBRARIES "${save_LIBS}")
	endif()
endif()

set(have_libuv FALSE)
if(libuv)
    pkg_check_modules(LIBUV "libuv >= 1.13")
    if(LIBUV_FOUND)
        writeToConfigFile(HAVE_LIBUV 1 "Define to 1 if you have libuv." "${PROJECT_SOURCE_DIR}/src")
        set(have_libuv TRUE)
        set(HAVE_LIBUV TRUE)
    else()
        message(WARNING "ARIA2_DEP_NOT_MET([libuv])")
    endif()
endif()


set(have_libxml2 FALSE)
if(libxml2)
    # find_package(LibXml2 2.6.24)
    pkg_check_modules(LibXml2 "libxml-2.0 >= 2.6.24")  # to install it: sudo apt-get install libxml2-dev
    if(LibXml2_FOUND)
        set(have_libxml2 TRUE)
        writeToConfigFile(HAVE_LIBXML2 1 "Define to 1 if you have libxml2." "${PROJECT_SOURCE_DIR}/src")
    else()
        message(WARNING "ARIA2_DEP_NOT_MET([libxml2]). Install it with: sudo apt-get install libxml2-dev")
    endif()
endif()

set(have_libexpat FALSE)
if(libexpat AND NOT ${have_libxml2})
    # find_package(EXPAT REQUIRED)
    pkg_check_modules(EXPAT "expat") # to install it: sudo apt-get install libexpat1-dev
    if(EXPAT_FOUND)
        set(have_libexpat TRUE)
        writeToConfigFile(HAVE_LIBEXPAT 1 "Define to 1 if you have libexpat." "${PROJECT_SOURCE_DIR}/src")
    else()
        message(WARNING "ARIA2_DEP_NOT_MET([libexpat]). Install it with: sudo apt-get install libexpat1-dev")
    endif()
endif()

set(have_sqlite3 FALSE)
if(sqlite3)
    # find_package(SQLite3 REQUIRED)
    pkg_check_modules(SQLite3 "sqlite3") # to install it: sudo apt-get install libsqlite3-dev
    if(SQLite3_FOUND)
        set(have_sqlite3 TRUE)
        writeToConfigFile(HAVE_SQLITE3 1 "Define to 1 if you have sqlite3." "${PROJECT_SOURCE_DIR}/src")
        check_library_exists(${SQLite3_LIBRARIES} sqlite3_open_v2 "" SQLITE3_LIBRARY_EXISTS)
        if(NOT SQLITE3_LIBRARY_EXISTS)
            message(WARNING "Cannot find the function: sqlite3_open_v2() from sqlite3")
            writeToConfigFile(HAVE_SQLITE3_OPEN_V2 0 "Define to 1 if you have the `sqlite3_open_v2' function." "${PROJECT_SOURCE_DIR}/src")
        endif()
    else()
        message(WARNING "ARIA2_DEP_NOT_MET([sqlite3]). Install it with: sudo apt-get install libsqlite3-dev")
    endif()
endif()

if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Darwin")
    set(have_osx YES)
elseif(CMAKE_HOST_SYSTEM_NAME STREQUAL "Mingw")
    check_include_files("ws2tcpip.h" HAVE_WS2TCPIP_H)
    check_include_files("winsock.2.h" HAVE_WINSOCK2_H)
    check_include_files("windows.h" HAVE_WINDOWS_H)
    # check_include_files("mmsystem.h" HAVE_MMSYSTEM_H)
    # check_include_files("io.h" HAVE_IO_H)
    # check_include_files("iphlpapi.h" HAVE_IPHLPAPI_H)
    # check_include_files("winioctl.h" HAVE_WINIOCTL_H)
    # check_include_files("share.h" HAVE_SHARE_H)
endif()


if(NOT ssl)
    set(appletls NO)
    set(wintls NO)
    set(libnettle NO)
    set(libgcrypt NO)
    set(gnutls NO)
    set(openssl NO)
endif()


set(have_nativetls FALSE)
set(have_appletls FALSE)
if(appletls)
    message("Whether to enable Mac OS X native SSL/TLS")
    if(have_osx)
        message("Define to 1 if you have Apple TLS")
        writeToConfigFile(HAVE_APPLETLS 1 "Define to 1 if you have Apple TLS" "${PROJECT_SOURCE_DIR}/src")

        string(APPEND APPLETLS_LDFLAGS "-framework CoreFoundation -framework Security")

        set(have_appletls TRUE)
        set(have_ssl TRUE)
        set(have_nativetls TRUE)
    else()
        message("ARIA2_DEP_NOT_MET([appletls])")
    endif()
endif()

set(have_wintls FALSE)
if(wintls)
    find_package(crypt32 REQUIRED)
    if(crypt32_FOUND)
        check_library_exists(crypt32 main "" CRYPT32_LIBRARY_EXISTS)
    endif()

    find_package(secur32 REQUIRED)
    if(secur32_FOUND)
        check_library_exists(secur32 main "" SECUR32_LIBRARY_EXISTS)
    endif()

    find_package(advapi32 REQUIRED)
    if(advapi32_FOUND)
        check_library_exists(advapi32 main "" ADVAPI32_LIBRARY_EXISTS)
    endif()

    if(${CRYPT32_LIBRARY_EXISTS} AND ${SECUR32_LIBRARY_EXISTS} AND ${ADVAPI32_LIBRARY_EXISTS})
        set(have_wintls_libs TRUE)
    endif()

    check_c_source_compiles("
        #include <windows.h>
        #include <wincrypt.h>

        #ifndef SECURITY_WIN32
        #define SECURITY_WIN32 1
        #endif

        #include <security.h>

        int main(void) {
            return 0;
        }
    " WINTLS_HEADERS_COMPILES)

    if(WINTLS_HEADERS_COMPILES AND have_wintls_libs)
        set(have_wintls_headers TRUE)
    else()
        set(have_wintls_headers FALSE)
    endif()

    if(have_wintls_libs AND have_wintls_headers)
        writeToConfigFile(SECURITY_WIN32 1 "Use security.h in WIN32 mode" "${PROJECT_SOURCE_DIR}/src")

        set(WINTLS_LIBS "-lcrypt32 -lsecur32 -ladvapi32")

        set(have_wintls TRUE)
        set(have_ssl TRUE)
        set(have_nativetls TRUE)
    else()
        set(have_wintls FALSE)
    endif()

    if(NOT have_wintls AND wintls)
        message("ARIA2_DEP_NOT_MET[wintls]")
    endif()
endif()

set(have_libgnutls FALSE)
if(gnutls AND NOT have_ssl)
    # find_package(GnuTLS 2.2.0)
    pkg_check_modules(GnuTLS REQUIRED "gnutls >= 2.2.0")  # sudo apt-get install gnutls-dev
    if(GnuTLS_FOUND)
        set(have_libgnutls TRUE)
    endif()
    if(have_libgnutls)
        set(have_ssl TRUE)
        writeToConfigFile(HAVE_LIBGNUTLS 1 "Define to 1 if you have libgnutls" "${PROJECT_SOURCE_DIR}/src")
        check_library_exists(${GnuTLS_LIBRARIES} gnutls_certificate_set_x509_system_trust "" GNUTLS_LIBRARY_EXISTS)
        if(NOT GNUTLS_LIBRARY_EXISTS)
            message(WARNING "The gnutls_certificate_set_x509_system_trust() cannot be found")
            writeToConfigFile(HAVE_GNUTLS_CERTIFICATE_SET_X509_SYSTEM_TRUST 0 "Define to 1 if you have the `gnutls_certificate_set_x509_system_trust' function." "${PROJECT_SOURCE_DIR}/src")
        endif()
    else()
        message("ARIA2_DEP_NOT_MET([gnutls]). Install it with: sudo apt-get install gnutls-dev")
    endif()
endif()

set(have_openssl FALSE)
if(openssl)
    # find_package(OpenSSL 0.9.8 REQUIRED)
    pkg_check_modules(OpenSSL REQUIRED "openssl >= 0.9.8")  # sudo apt-get install libssl-dev
    if(OpenSSL_FOUND)
        set(have_openssl TRUE)
    endif()

    if(have_openssl)
        set(have_ssl TRUE)
        writeToConfigFile(HAVE_OPENSSL 1 "Define to 1 if you have openssl." "${PROJECT_SOURCE_DIR}/src")

        set(save_LIBS "${CMAKE_REQUIRED_LIBRARIES}")
        string(APPEND CMAKE_REQUIRED_LIBRARIES " ${OpenSSL_LIBRARIES}")

        check_symbol_exists(EVP_DigestInit_ex "openssl/evp.h" EVP_DIGESTINIT_EX_SYMBOL_EXISTS)
        if(EVP_DIGESTINIT_EX_SYMBOL_EXISTS)
            writeToConfigFile(HAVE_OLD_OPENSSL 1 "Define to 1 if you have old openssl." "${PROJECT_SOURCE_DIR}/src")
        endif()

        check_symbol_exists(EVP_sha224 "openssl/evp.h" EVP_SHA224_SYMBOL_EXISTS)
        writeToConfigFile(HAVE_EVP_SHA224 1 "Define to 1 if you have the `EVP_sha224' function." "${PROJECT_SOURCE_DIR}/src")

        check_symbol_exists(EVP_sha256 "openssl/evp.h" EVP_SHA256_SYMBOL_EXISTS)
        writeToConfigFile(HAVE_EVP_SHA256 1 "Define to 1 if you have the `EVP_sha256' function." "${PROJECT_SOURCE_DIR}/src")

        check_symbol_exists(EVP_sha384 "openssl/evp.h" EVP_SHA384_SYMBOL_EXISTS)
        writeToConfigFile(HAVE_EVP_SHA384 1 "Define to 1 if you have the `EVP_sha384' function." "${PROJECT_SOURCE_DIR}/src")

        check_symbol_exists(EVP_sha512 "openssl/evp.h" EVP_SHA512_SYMBOL_EXISTS)
        writeToConfigFile(HAVE_EVP_SHA512 1 "Define to 1 if you have the `EVP_sha512' function." "${PROJECT_SOURCE_DIR}/src")

        set(CMAKE_REQUIRED_LIBRARIES "${save_LIBS}")

    else()
        message(WARNING "ARIA2_DEP_NOT_MET([openssl]). Install it with: sudo apt-get install libssl-dev")
    endif()
endif()

set(have_libnettle FALSE)
set(have_libgmp FALSE)
set(have_libgcrypt FALSE)
if(NOT have_openssl)
    if(libnettle AND NOT have_nativetls)
        pkg_check_modules(LIBNETTLE REQUIRED "nettle") # sudo apt-get install nettle-dev
        if(LIBNETTLE_FOUND)
            set(have_libnettle TRUE)
            writeToConfigFile(HAVE_LIBNETTLE 1 "Define to 1 if you have libnettle." "${PROJECT_SOURCE_DIR}/src")
        else()
            message(WARNING "ARIA2_DEP_NOT_MET([nettle]). Install it with: sudo apt-get install nettle-dev")
        endif()
    endif()

    if(libgmp AND (have_libnettle OR have_nativetls) AND bittorrent)  # DONE: native_tls has to be placed into some other places in the code
        pkg_check_modules(GmpLib REQUIRED "gmp")  # apt-get install libgmp-dev OR libgmp3-dev
        set(save_LIBS "${CMAKE_REQUIRED_LIBRARIES}")
        string(APPEND CMAKE_REQUIRED_LIBRARIES " ${GmpLib_LIBRARIES}")
        check_symbol_exists(__gmpz_init "gmp.h" GMPZ_INIT_SYMBOL_EXISTS)
        if(GMPZ_INIT_SYMBOL_EXISTS)
            set(have_libgmp TRUE)
            set(LIBGMP_CFLAGS "")
            set(LIBGMP_LIBS "-lgmp")

            writeToConfigFile(HAVE_LIBGMP 1 "Define to 1 if you have libgmp." "${PROJECT_SOURCE_DIR}/src")

            check_symbol_exists(__gmpz_powm_sec "gmp.h" GMPZ_POWN_SEC_SYMBOL_EXISTS)
            if(GMPZ_POWN_SEC_SYMBOL_EXISTS)
                writeToConfigFile(HAVE_GMP_SEC 1 "Define to 1 if you have a GMP with sec functions." "${PROJECT_SOURCE_DIR}/src")
            endif()

        else()
            message(WARNING "libgmp not found")
            message(WARNING "ARIA2_DEP_NOT_MET([libgmp]). Install it with: apt-get install libgmp-dev")
        endif()
        set(CMAKE_REQUIRED_LIBRARIES "${save_LIBS}")
    endif()

    if(libgcrypt AND NOT have_nativetls AND NOT have_libnettle)
        pkg_check_modules(GCRYPT REQUIRED "libgcrypt >= 1.2.4")  # sudo apt-get install libgcrypt20-dev
        if(GCRYPT_FOUND)
            check_library_exists(gcrypt gcry_cipher_authenticate "" GCRYPT_LIBRARY_EXISTS)  # make sure that library exists by checking a typical function
            if(GCRYPT_LIBRARY_EXISTS)
                writeToConfigFile(HAVE_LIBGCRYPT 1 "Define to 1 if you have libgcrypt." "${PROJECT_SOURCE_DIR}/src")
                set(have_libgcrypt TRUE)
            endif()
        else()
            message(WARNING "Configure was generated without libgcrypt detection. libgcrypt detection is disabled")
        endif()
    endif()
endif()

set(have_libssh2 FALSE)
if(libssh2)
    pkg_check_modules(LIBSSH2 REQUIRED "libssh2")  # sudo apt-get install libssh2-1-dev
    if(LIBSSH2_FOUND)
        set(have_libssh2 TRUE)
        writeToConfigFile(HAVE_LIBSSH2 1 "Define to 1 if you have libssh2." "${PROJECT_SOURCE_DIR}/src")

        if(ARIA2_STATIC)
            string(APPEND LIBSSH2_CFLAGS " -DLIBSSH2_API")
        endif()
    else()
        message(WARNING "ARIA2_DEP_NOT_MET([libssh2]). Install it with: sudo apt-get install libssh2-1-dev")
    endif()
endif()


set(have_libcares FALSE)
if(libcares)
    pkg_check_modules(LIBCARES "libcares >= 1.16.0")  # sudo apt-get install libc-ares-dev
    if(LIBCARES_FOUND)
            set(have_libcares TRUE)
            writeToConfigFile(HAVE_LIBCARES 1 "Define to 1 if you have libcares" "${PROJECT_SOURCE_DIR}/src")
    else()
            message(WARNING "ARIA2_DEP_NOT_MET([libcares). Install it with: sudo apt-get install libc-ares-dev")
    endif()
endif()

set(use_md "")
if(have_appletls)
    set(use_md "apple")
    writeToConfigFile(USE_APPLE_MD 1 "What message digest implementation to use" "${PROJECT_SOURCE_DIR}/src")
elseif(have_libnettle)
    writeToConfigFile(USE_LIBNETTLE_MD 1 "What message digest implementation to use" "${PROJECT_SOURCE_DIR}/src")
    set(use_md "libnettle")
elseif(have_libcrypt)
    writeToConfigFile(USE_LIBCRYPT_MD 1 "What message digest implementation to use" "${PROJECT_SOURCE_DIR}/src")
    set(use_md "libcrypt")
elseif(have_openssl)
    writeToConfigFile(USE_OPENSSL_MD 1 "What message digest implementation to use" "${PROJECT_SOURCE_DIR}/src")
    set(use_md "openssl")
else()
    writeToConfigFile(USE_INTERNAL_MD 1 "What message digest implementation to use" "${PROJECT_SOURCE_DIR}/src")
    set(use_md "internal")
endif()

if(have_ssl)
    writeToConfigFile(ENABLE_SSL 1 "Define to 1 if ssl support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(ENABLE_SSL TRUE)
else()
    set(have_ssl no)
    set(ENABLE_SSL FALSE)
endif()

# TODOm: this can be done more clearly with a list of the variables that I want to check if they
# are true or false.

if(have_osx)
    set(HAVE_OSX TRUE)
endif()
if(have_appletls)
    set(HAVE_APPLETLS TRUE)
else()
    set(HAVE_APPLETLS FALSE)
endif()
if(have_wintls)
    set(HAVE_WINTLS TRUE)
endif()
if(use_md STREQUAL "apple")
    set(USE_APPLE_MD TRUE)
endif()
if(use_md STREQUAL "windows")
    set(USE_WINDOWS_MD TRUE)
endif()
if(have_libgnutls)
    set(HAVE_LIBGNUTLS TRUE)
endif()
if(have_libnettle)
    set(HAVE_LIBNETTLE TRUE)
endif()
if(use_md STREQUAL "libnettle")
    set(USE_LIBNETTLE_MD TRUE)
endif()
if(have_libgmp)
    set(HAVE_LIBGMP TRUE)
endif()
if(have_libgcrypt)
    set(HAVE_LIBGCRYPT TRUE)
endif()
if(use_md STREQUAL "libgcrypt")
    set(USE_LIBGCRYPT_MD TRUE)
endif()
if(have_openssl)
    set(HAVE_OPENSSL TRUE)
endif()
if(use_md STREQUAL "openssl")
    set(USE_OPENSSL_MD TRUE)
endif()
if(use_md STREQUAL "internal")
    set(USE_INTERNAL_MD TRUE)
endif()

if(have_libgmp OR have_libgcrypt OR have_openssl)
    set(USE_INTERNAL_BIGNUM FALSE)
else()
    writeToConfigFile(USE_INTERNAL_BIGNUM 1 "Define to 1 if internal BIGNUM support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(USE_INTERNAL_BIGNUM TRUE)
endif()

if(have_libnettle OR have_libgcrypt OR have_openssl)
    set(USE_INTERNAL_ARC4 FALSE)
else()
    writeToConfigFile(USE_INTERNAL_ARC4 1 "Define to 1 if internal ARC4 support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(USE_INTERNAL_ARC4 TRUE)
endif()

if(bittorrent)
    writeToConfigFile(ENABLE_BITTORRENT 1 "Define to 1 if BitTorrent support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(ENABLE_BITTORRENT TRUE)
else()
    if(bittorrent)
        message(WARNING "ARIA2_FET_NOT_SUPPORTED([bittorrent])")
    endif()
    set(bittorrent FALSE)
    set(ENABLE_BITTORRENT FALSE)
endif()

if((have_libxml2 OR have_libexpat) AND metalink)
    writeToConfigFile(ENABLE_METALINK 1 "Define to 1 if Metalink support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(ENABLE_METALINK TRUE)
else()
    if(metalink)
        message(WARNING "ARIA2_FET_NOT_SUPPORTED([metalink])")
    endif()
    set(metalink FALSE)
    set(ENABLE_METALINK FALSE)
endif()

if(have_libxml2 OR have_libexpat)
    set(HAVE_SOME_XMLLIB TRUE)
    set(enable_xml_rpc TRUE)
else()
    set(enable_xml_rpc FALSE)
endif()

if(enable_xml_rpc)
    writeToConfigFile(ENABLE_XML_RPC 1 "Define to 1 if XML-RPC support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(ENABLE_XML_RPC TRUE)
endif()

if(have_libxml2)
    set(HAVE_LIBXML2 TRUE)
endif()

if(have_libexpat)
    set(HAVE_LIBEXPAT TRUE)
endif()

if(have_libcares)
    writeToConfigFile(ENABLE_ASYNC_DNS 1 "Define to 1 if asynchronous DNS support is enabled." "${PROJECT_SOURCE_DIR}/src")
    set(ENABLE_ASYNC_DNS TRUE)
else()
    set(ENABLE_ASYNC_DNS FALSE)
endif()

if(have_zlib)
    set(HAVE_ZLIB TRUE)
endif()

if(have_sqlite3)
    set(HAVE_SQLITE3 TRUE)
endif()

if(have_libssh2)
    set(HAVE_LIBSSH2 TRUE)
endif()

if(CMAKE_SYSTEM_NAME STREQUAL "SunOS")
    set(save_LIBS "${CMAKE_REQUIRED_LIBRARIES}")
    check_symbol_exists(getaddrinfo "nsl.h;socket.h" GETADDRINFO_SYMBOL_EXISTS)
    if(GETADDRINFO_SYMBOL_EXISTS)
        string(APPEND EXTRALIBS " nsl socket ${CMAKE_REQUIRED_LIBRARIES}")
    endif()

    set(CMAKE_REQUIRED_LIBRARIES ${save_LIBS})
endif()

check_include_file(alloca.h HAVE_ALLOCA_HEADER)
if(HAVE_ALLOCA_HEADER)
	message("The alloca.h exists")
    writeToConfigFile(HAVE_ALLOCA_H 1 "Define to 1 if <alloca.h> works." "${PROJECT_SOURCE_DIR}/src")
endif()

# after the alloca.h header should be the alloca function
check_symbol_exists(alloca "alloca.h" ALLOCA_FUNC_SYMBOL_EXISTS)
if(ALLOCA_FUNC_SYMBOL_EXISTS)
	message("The alloca() was found")
endif()

list(APPEND HEADER_FILES argz.h; arpa/inet.h; fcntl.h; float.h; langinfo.h; libintl.h; limits.h; locale.h; malloc.h;
                        netdb.h; netinet/tcp.h; stdio_ext.h; stdlib.h; string.h; strings.h; sys/ioctl.h; sys/param.h;
                        sys/resource.h; sys/signal.h; sys/time.h; sys/utsname.h; termios.h; unistd.h; wchar.h; ifaddrs.h; pwd.h
)

check_include_files("${HEADER_FILES}" HAVE_HEADER_FILES)

check_include_file(sys/uio.h HAVE_SYS_UIO_HEADER)
if(HAVE_SYS_UIO_HEADER)
    writeToConfigFile(HAVE_SYS_UIO_H 1 "Define to 1 if you have the <sys/uio.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(utime.h HAVE_UTIME_HEADER)
if(HAVE_UTIME_HEADER)
    writeToConfigFile(HAVE_UTIME_H 1 "Define to 1 if you have the <utime.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(netdb.h HAVE_NETDB_HEADER)
if(HAVE_NETDB_HEADER)
    writeToConfigFile(HAVE_NETDB_H 1 "Define to 1 if you have the <netdb.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(netinet/tcp.h HAVE_NETINET_TCP_HEADER)
if(HAVE_NETINET_TCP_HEADER)
    writeToConfigFile(HAVE_NETINET_TCP_H 1 "Define to 1 if you have the <netinet/tcp.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(signal.h HAVE_SIGNAL_HEADER)
if(HAVE_SIGNAL_HEADER)
    writeToConfigFile(HAVE_SIGNAL_H 1 "Define to 1 if you have <signal.h> header file" "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(sys/types.h HAVE_SYS_TYPES_HEADER)
if(HAVE_SYS_TYPES_HEADER)
    writeToConfigFile(HAVE_SYS_TYPES_H 1 "Define to 1 if tou have the <sys/types.h> header file" "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(poll.h HAVE_POLL_HEADER)
if(HAVE_POLL_HEADER)
    writeToConfigFile(HAVE_POLL_H 1 "Define to 1 if you have the <poll.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(netinet/in.h HAVE_NETINET_IN_HEADER)
if(HAVE_NETINET_IN_HEADER)
    writeToConfigFile(HAVE_NETINET_IN_H 1 "Define to 1 if you have the <netinet/in.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(sys/socket.h HAVE_SYS_SOCKET_HEADER)
if(HAVE_SYS_SOCKET_HEADER)
    writeToConfigFile(HAVE_SYS_SOCKET_H 1 "Define to 1 if you have the <sys/socket.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(inttypes.h HAVE_INTTYPES_HEADER)
if(HAVE_INTTYPES_HEADER)
    writeToConfigFile(HAVE_INTTYPES_H 1 "Define to 1 if you have the <inttypes.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(stdint.h HAVE_STDINT_HEADER)
if(HAVE_STDINT_HEADER)
    writeToConfigFile(HAVE_STDINT_H 1 "Define to 1 if you have the <stdint.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(stddef.h HAVE_STDDEF_HEADER)
if(HAVE_STDDEF_HEADER)
    writeToConfigFile(HAVE_STDDEF_H 1 "Define to 1 if you have the <stddef.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_include_file(port.h HAVE_PORT_HEADER)
if(HAVE_PORT_HEADER)
    writeToConfigFile(HAVE_PORT_H 1 "Define to 1 if you have the <port.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_type_size(size_t HAVE_SIZEOF_SIZE_T)
if(HAVE_SIZEOF_SIZE_T)
	message(STATUS "The size_t exists with size ${HAVE_SIZEOF_SIZE_T}")
endif()

check_type_size(ssize_t HAVE_SSIZEOF_SIZE_T)
if(HAVE_SSIZEOF_SIZE_T)
    message(STATUS "The ssize_t exists with size: ${HAVE_SSIZEOF_SIZE_T}")
endif()

check_include_file("sys/time.h" HAVE_SYS_TIME_HEADER)  # sys/time.h implied to: /usr/include/x86_64-linux-gnu/sys/time.h
if(NOT HAVE_SYS_TIME)
    message(WARNING "The sys/time.h was not found")
endif()

# in order to be able to find the C struct, I have to enable C language
# set(CMAKE_C_STANDARD 11)
# set(CMAKE_C_STANDARD_REQUIRED TRUE)
# now it will be able to find the c struct
check_struct_has_member(
    "struct timespec"
    tv_sec
    time.h
    have_timespec
)

if(have_timespec)
    writeToConfigFile(HAVE_A2_STRUCT_TIMESPEC 1 "Define to 1 if the system has the type `struct timespec'." "${PROJECT_SOURCE_DIR}/src")
endif()

find_package(Gettext 0.19)  # apt-get install gettext
if(NOT Gettext_FOUND)
    message(WARNING "The gnu-gettext was NOT found")
else()
    writeToConfigFile(HAVE_GETTEXT 1 "Define if the GNU gettext() function is already present or preinstalled." "${PROJECT_SOURCE_DIR}/src")
endif()

find_package(Intl) # apt-get install gettext
if(NOT Intl_FOUND)
    message(WARNING "The libintl was NOT found")
endif()

# verify that libintl.h header exists
check_include_file(libintl.h HAVE_LIBINTL_HEADER)
if(NOT HAVE_LIBINTL_HEADER)
    message(WARNING "Header libintl.h not found")
else()
    writeToConfigFile(HAVE_LIBINTL_H 1 "Define to 1 if you have the <libintl.h> header file." "${PROJECT_SOURCE_DIR}/src")
endif()

check_cxx_symbol_exists(error_at_line "error.h" ERROR_AT_LINE_SYMBOL_EXISTS)
if(NOT ERROR_AT_LINE_SYMBOL_EXISTS)
    message(WARNING "error_at_line function was NOT found")
endif()

check_cxx_symbol_exists(memcmp "cstring" MEMCMP_SYMBOL_EXISTS)
if(NOT MEMCMP_SYMBOL_EXISTS)
    message(WARNING "memcmp function was NOT found")
endif()

check_cxx_symbol_exists(mktime "ctime" MKTIME_SYMBOL_EXISTS)
if(NOT MKTIME_SYMBOL_EXISTS)
    message(WARNING "mktime was NOT found")
endif()

# AC_FUNC_SELECT_ARGTYPES  # OBSOLETE option. Not included here

check_cxx_symbol_exists(stat "sys/stat.h" STAT_SYMBOL_EXISTS)
if(NOT STAT_SYMBOL_EXISTS)
    message(WARNING "stat was NOT found")
endif()

check_cxx_symbol_exists(strftime "ctime" STRFTIME_SYMBOL_EXISTS)
if(NOT STRFTIME_SYMBOL_EXISTS)
    message(WARNING "strftime was NOT found")
endif()

check_cxx_symbol_exists(vprintf "cstdio" VPRINTF_SYMBOL_EXISTS)
if(NOT VPRINTF_SYMBOL_EXISTS )
    message(WARNING "vrpintf was NOT found")
endif()

check_cxx_symbol_exists(fork "unistd.h" FORK_SYMBOL_EXISTS)
if(NOT FORK_SYMBOL_EXISTS)
    message(WARNING "fork was NOT found")
endif()

check_cxx_symbol_exists(strtod "stdlib.h" STRTOD_SYMBOL_EXISTS)
if(NOT STRTOD_SYMBOL_EXISTS)
    message(WARNING "strtod was NOT found")
endif()

check_cxx_symbol_exists(__argz_count "argz.h" ARGZ_COUNT_SYMBOL_EXISTS)
if(NOT ARGZ_COUNT_SYMBOL_EXISTS)
    message(WARNING "The argz was NOT found")
endif()

check_cxx_symbol_exists(__argz_next "argz.h" ARGZ_NEXT_SYMBOL_EXISTS)
if(NOT ARGZ_NEXT_SYMBOL_EXISTS)
    message(WARNING "The argz_next was NOT found")
endif()

check_cxx_symbol_exists(__argz_stringify "argz.h" STRINGIFY_SYMBOL_EXISTS)
if(NOT STRINGIFY_SYMBOL_EXISTS)
    message(WARNING "The __argz_stringify was NOT found")
endif()

check_cxx_symbol_exists(atexit "stdlib.h" ATEXIT_SYMBOL_EXISTS)
if(NOT ATEXIT_SYMBOL_EXISTS)
    message(WARNING "The atexit was NOT found")
endif()

check_cxx_symbol_exists(ftruncate "unistd.h" FTRUNCATE_SYMBOL_EXISTS)
if(NOT FTRUNCATE_SYMBOL_EXISTS)
    message(WARNING "The ftruncate was NOT found")
endif()

check_cxx_symbol_exists(getcwd "unistd.h" GETCWD_SYMBOL_EXISTS)
if(NOT GETCWD_SYMBOL_EXISTS)
    message(WARNING "The getcwd was NOT found")
endif()

check_cxx_symbol_exists(getentropy "unistd.h" ENTROPY_SYMBOL_EXISTS)
if(NOT ENTROPY_SYMBOL_EXISTS)
    message(WARNING "The getentropy was NOT found")
endif()

check_cxx_symbol_exists(gethostbyaddr "netdb.h" HOSTBYADDR_SYMBOL_EXISTS)
if(NOT HOSTBYADDR_SYMBOL_EXISTS)
    message(WARNING "The gethostbyaddr was NOT found")
endif()

check_cxx_symbol_exists(gethostbyname "netdb.h" HOSTBYNAME_SYMBOL_EXISTS)
if(NOT HOSTBYNAME_SYMBOL_EXISTS)
    message(WARNING "The gethostbyname was NOT found")
endif()

check_cxx_symbol_exists(getifaddrs "ifaddrs.h" IFADDRS_SYMBOL_EXISTS)
if(NOT IFADDRS_SYMBOL_EXISTS)
    message(WARNING "The getifaddrs was NOT found")
endif()

check_cxx_symbol_exists(getpagesize "unistd.h" PAGESIZE_SYMBOL_EXISTS)
if(NOT PAGESIZE_SYMBOL_EXISTS)
    message(WARNING "The getpagesize function was NOT found")
endif()

check_symbol_exists(memchr "string.h" MEMCHR_SYMBOL_EXISTS)
if(NOT MEMCHR_SYMBOL_EXISTS)
    message(WARNING "The memchr was NOT found")
endif()

check_cxx_symbol_exists(memmove "string.h" MEMMOVE_SYMBOL_EXISTS)
if(NOT MEMMOVE_SYMBOL_EXISTS)
    message(WARNING "The memmove was NOT found")
endif()

check_cxx_symbol_exists(mempcpy "string.h" MEMPCPY_SYMBOL_EXISTS)
if(NOT MEMPCPY_SYMBOL_EXISTS)
    message(WARNING "The mempcpy was NOT found")
endif()

check_cxx_symbol_exists(memset "string.h" MEMSET_SYMBOL_EXISTS)
if(NOT MEMSET_SYMBOL_EXISTS)
    message(WARNING "The memset was NOT found")
endif()

check_cxx_symbol_exists(mkdir "sys/stat.h" MKDIR_SYMBOL_EXISTS)
if(NOT MKDIR_SYMBOL_EXISTS)
    message(WARNING "The mkdir was NOT found")
endif()

check_cxx_symbol_exists(mmap "sys/mman.h" MMAP_SYMBOL_EXISTS)
if(NOT MMAP_SYMBOL_EXISTS)
    message(WARNING "The mmap was NOT found")
endif()

check_cxx_symbol_exists(munmap "sys/mman.h" MUNMAP_SYMBOL_EXISTS)
if(NOT MUNMAP_SYMBOL_EXISTS)
    message(WARNING "The munmap was NOT found")
endif()

check_cxx_symbol_exists(nl_langinfo "langinfo.h" LANGINFO_SYMBOL_EXISTS)
if(NOT LANGINFO_SYMBOL_EXISTS)
    message(WARNING "The nl_langinfo was NOT found")
endif()

check_cxx_symbol_exists(posix_fadvise "fcntl.h" POSIXFADVISE_SYMBOL_EXISTS)
if(NOT POSIXFADVISE_SYMBOL_EXISTS)
    message(WARNING "The posix_fadvise was NOT found")
endif()

check_cxx_symbol_exists(posix_memalign "stdlib.h" POSIXMEMALIGN_SYMBOL_EXISTS)
if(NOT POSIXMEMALIGN_SYMBOL_EXISTS)
    message(WARNING "The posix_memalign was NOT found")
endif()

check_cxx_symbol_exists(pow "tgmath.h" POW_SYMBOL_EXISTS)
if(NOT POW_SYMBOL_EXISTS)
    message(WARNING "The pow was NOT found")
endif()

check_cxx_symbol_exists(putenv "stdlib.h" PUTENV_SYMBOL_EXISTS)
if(NOT PUTENV_SYMBOL_EXISTS)
    message(WARNING "The putenv was NOT found")
endif()

check_cxx_symbol_exists(rmdir "unistd.h" RMDIR_SYMBOL_EXISTS)
if(NOT RMDIR_SYMBOL_EXISTS)
    message(WARNING "The rmdir was NOT found")
endif()

check_cxx_symbol_exists(select "sys/select.h" SELECT_SYMBOL_EXISTS)
if(NOT SELECT_SYMBOL_EXISTS)
    message(WARNING "The select was NOT found")
endif()

check_cxx_symbol_exists(setlocale "locale.h" LOCALE_SYMBOL_EXISTS)
if(NOT LOCALE_SYMBOL_EXISTS)
    message(WARNING "The setlocale was NOT found")
endif()

check_cxx_symbol_exists(sigaction "signal.h" SIGACTION_SYMBOL_EXISTS)
if(NOT SIGACTION_SYMBOL_EXISTS)
    message(WARNING "The sigaction was NOT found")
endif()

check_cxx_symbol_exists(sleep "unistd.h" SLEEP_SYMBOL_EXISTS)
if(NOT SLEEP_SYMBOL_EXISTS)
    message(WARNING "The sleep was NOT found")
else()
    writeToConfigFile(HAVE_SLEEP 1 "Define to 1 if you have the `sleep' function." "${PROJECT_SOURCE_DIR}/src")
endif()

check_cxx_symbol_exists(socket "sys/socket.h" SOCKET_SYMBOL_EXISTS)
if(NOT SOCKET_SYMBOL_EXISTS)
    message(WARNING "The socket was NOT found")
endif()

check_cxx_symbol_exists(stpcpy "string.h" STPCPY_SYMBOL_EXISTS)
if(NOT STPCPY_SYMBOL_EXISTS)
    message(WARNING "The stpcpy was NOT found")
endif()

check_cxx_symbol_exists(strcasecmp "strings.h" STRCASECMP_SYMBOL_EXISTS)
if(NOT STRCASECMP_SYMBOL_EXISTS)
    message(WARNING "The strcasecmp was NOT found")
endif()

check_symbol_exists(strchr "string.h" STRCHR_SYMBOL_EXISTS)
if(NOT STRCHR_SYMBOL_EXISTS)
    message(WARNING "The strchr was NOT found")
endif()

check_cxx_symbol_exists(strcspn "string.h" STRCSPN_SYMBOL_EXISTS)
if(NOT STRCSPN_SYMBOL_EXISTS)
    message(WARNING "The strcspn was NOT found")
endif()

check_cxx_symbol_exists(strdup "string.h" STRDUP_SYMBOL_EXISTS)
if(NOT STRDUP_SYMBOL_EXISTS)
    message(WARNING "The strdup was NOT found")
endif()

check_cxx_symbol_exists(strerror "string.h" STRERROR_SYMBOL_EXISTS)
if(NOT STRERROR_SYMBOL_EXISTS)
    message(WARNING "The strerror was NOT found")
endif()

check_cxx_symbol_exists(strncasecmp "strings.h" STRNCASECMP_SYMBOL_EXISTS)
if(NOT STRNCASECMP_SYMBOL_EXISTS)
    message(WARNING "The strncasecmp was NOT found")
endif()

check_symbol_exists(strstr "string.h" STRSTR_SYMBOL_EXISTS)
if(NOT STRSTR_SYMBOL_EXISTS)
    message(WARNING "The strstr was NOT found")
endif()

check_cxx_symbol_exists(strtol "stdlib.h" STRTOL_SYMBOL_EXISTS)
if(NOT STRTOL_SYMBOL_EXISTS)
    message(WARNING "The strtol was NOT found")
endif()

check_cxx_symbol_exists(strtoul "stdlib.h" STRTOUL_SYMBOL_EXISTS)
if(NOT STRTOUL_SYMBOL_EXISTS)
    message(WARNING "The strtoul was NOT found")
endif()

check_cxx_symbol_exists(tzset "time.h" TZSET_SYMBOL_EXISTS)
if(NOT TZSET_SYMBOL_EXISTS)
    message(WARNING "The tzset was NOT found")
endif()

check_cxx_symbol_exists(unsetenv "stdlib.h" UNSETENV_SYMBOL_EXISTS)
if(NOT UNSETENV_SYMBOL_EXISTS)
    message(WARNING "The unsetenv was NOT found")
endif()

check_cxx_symbol_exists(usleep "unistd.h" USLEEP_SYMBOL_EXISTS)
if(NOT USLEEP_SYMBOL_EXISTS)
    message(WARNING "The usleep was NOT found")
else()
    writeToConfigFile(HAVE_USLEEP 1 "Define to 1 if you have the `usleep' function." "${PROJECT_SOURCE_DIR}/src")
endif()

check_cxx_symbol_exists(utime "utime.h" UTIME_SYMBOL_EXISTS)
if(NOT UTIME_SYMBOL_EXISTS)
    message(WARNING "The utime was NOT found")
endif()

check_cxx_symbol_exists(utimes "sys/time.h" UTIMES_SYMBOL_EXISTS)
if(NOT UTIMES_SYMBOL_EXISTS)
    message(WARNING "The utimes was NOT found")
endif()

if(tcmalloc AND jemalloc)
    message(FATAL_ERROR "Cannot use both, tcmalloc and jemalloc!")
endif()

set(have_tcmalloc FALSE)
if(tcmalloc)
    pkg_check_modules(TCMALLOC REQUIRED "libtcmalloc_minimal")
    if(TCMALLOC_FOUND)
        check_library_exists(tcmalloc_minimal malloc "" TCMALLOC_LIBRARY_EXISTS)
        if(TCMALLOC_LIBRARY_EXISTS)
            set(have_tcmalloc TRUE)
            set(TCMALLOC_CFLAGS)
            set(TCMALLOC_LIBS "-l${TCMALLOC_LIBRARIES}")  # ${TCMALLOC_LIBRARIES} evaluates to tcmalloc_minimal
        else()
            message(WARNING "ARIA2_DEP_NOT_MET([tcmalloc_minimal]). Install it with: sudo apt get install libgoogle-perftools-dev")
        endif()
    endif()
endif()

set(have_jemalloc FALSE)
if(jemalloc)
    pkg_check_modules(JEMALLOC REQUIRED jemalloc)
    if(NOT JEMALLOC_FOUND)
        check_library_exists(jemalloc malloc "" JEMALLOC_LIBRARY_EXISTS)
        if(JEMALLOC_LIBRARY_EXISTS)
            set(have_jemalloc TRUE)
            set(JEMALLOC_CFLAGS)
            set(JEMALLOC_LIBS "-l${JEMALLOC_LIBRARIES}")  # ${JEMALLOC_LIBRARIES} evaluates to jemalloc
        else()
            message(WARNING "ARIA2_DEP_NOT_MET([jemalloc (unprefixed)]). Install it with: sudo apt-get install libjemalloc-dev")
        endif()
    endif()
endif()

set(have_epoll FALSE)
if(epoll)
    check_symbol_exists(epoll_create "sys/epoll.h" EPOLL_SYMBOL_EXISTS)
    if(EPOLL_SYMBOL_EXISTS)
        writeToConfigFile(HAVE_EPOLL 1 "Define to 1 if epoll is available." "${PROJECT_SOURCE_DIR}/src")
        set(have_epoll TRUE)
    endif()
endif()

if(have_epoll)
    set(HAVE_EPOLL TRUE)
else()
    set(HAVE_EPOLL FALSE)
endif()

check_symbol_exists(posix_fallocate "fcntl.h" POSIX_FALLOCATE_SYMBOL_EXISTS)
if(NOT POSIX_FALLOCATE_SYMBOL_EXISTS)
   message(WARNING "posix_fallocate was NOT found")
endif()

check_c_source_compiles("
    #include <fcntl.h>
    int main() {
        fallocate(2, 0, 0, 4096);
        return 0;
    }" FALLOCATE_SOURCE_COMPILES
)

if(FALLOCATE_SOURCE_COMPILES)
    writeToConfigFile(HAVE_FALLOCATE 1 "Define to 1 if fallocatie is available" "${PROJECT_SOURCE_DIR}/src")
endif()

if(POSIX_FALLOCATE_SYMBOL_EXISTS OR FALLOCATE_SOURCE_COMPILES OR have_osx OR win_build)
    writeToConfigFile(HAVE_SOME_FALLOCATE 1 "Define to 1 if *_fallocate is available." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_SOME_FALLOCATE TRUE)
endif()

set(save_CPPFLAGS "${CPPFLAGS}")
string(APPEND CPPFLAGS " ${EXTRACPPFLAGS}")
message("Checking for asctime_r")
check_cxx_source_compiles("
    #include <time.h>
    struct tm r;
    char *c;

    int main() {
        char *res = asctime_r(&r, c);
        return 0;
    }" ASCTIME_R_SOURCE_COMPILES
)

if(ASCTIME_R_SOURCE_COMPILES)
    writeToConfigFile(HAVE_ASCTIME_R 1 "Define to 1 if you have the 'asctime_r' function or macro." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_ASCTIME_R TRUE)
else()
    message("NOT have asctime_r function")
    set(HAVE_ASCTIME_R FALSE)
endif()

message("Checking for localtime_r")
check_cxx_source_compiles("
    #include <time.h>
    time_t t;
    struct tm r;

    int main() {
        localtime_r(&t, &r);
        return 0;
    }" LOCALTIME_R_SOURCE_COMPILES
)

if(LOCALTIME_R_SOURCE_COMPILES)
    writeToConfigFile(HAVE_LOCALTIME_R 1 "Have localtime_r function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_LOCALTIME_R TRUE)
else()
    message("NOT have localtime_r function")
    set(HAVE_LOCALTIME_R FALSE)
endif()

set(CPPFLAGS "${save_CPPFLAGS}")

check_symbol_exists(basename "libgen.h" BASENAME_SYMBOL_EXISTS)
if(BASENAME_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_BASENAME 1 "Define to 1 if you have the 'basename' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_BASENAME TRUE)
else()
    set(HAVE_BASENAME FALSE)
endif()

check_symbol_exists(gai_strerror "netdb.h" GAI_STRERROR_SYMBOL_EXISTS)
if(GAI_STRERROR_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_GAI_STRERROR 1 "Define to 1 if you have the 'gai_strerror' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_GAI_STRERROR TRUE)
else()
    set(HAVE_GAI_STRERROR FALSE)
    writeToConfigFile(HAVE_GAI_STRERROR 0 "Define to 1 if you have the 'gai_strerror' function." "${PROJECT_SOURCE_DIR}/src")
endif()

check_symbol_exists(getaddrinfo "netdb.h" GETADDRINFO_SYMBOL_EXISTS)
if(GETADDRINFO_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_GETADDRINFO 1 "Define to 1 if you have the 'getaddrinfo' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_GETADDRINFO TRUE)
else()
    set(HAVE_GETADDRINFO FALSE)
    writeToConfigFile(HAVE_GETADDRINFO 0 "Define to 1 if you have the 'getaddrinfo' function." "${PROJECT_SOURCE_DIR}/src")
endif()

check_symbol_exists(gettimeofday "sys/time.h" GETTIMEOFDAY_SYMBOL_EXISTS)
if(GETTIMEOFDAY_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_GETTIMEOFDAY 1 "Define to 1 if you have the `gettimeofday' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_GETTIMEOFDAY TRUE)
else()
    set(HAVE_GETTIMEOFDAY FALSE)
    writeToConfigFile(HAVE_GETTIMEOFDAY 0 "Define to 1 if you have the `gettimeofday' function." "${PROJECT_SOURCE_DIR}/src")
endif()

set(localStrptimeLocation ${CMAKE_CURRENT_SOURCE_DIR}/src)
check_symbol_exists(strptime "${localStrptimeLocation}/strptime.h" STRPTIME_SYMBOL_EXISTS)
if(STRPTIME_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_STRPTIME 1 "Define to 1 if you have the 'strptime' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_STRPTIME TRUE)
else()
    set(HAVE_STRPTIME FALSE)
    writeToConfigFile(HAVE_STRPTIME 0 "Define to 1 if you have the 'strptime' function." "${PROJECT_SOURCE_DIR}/src")
endif()

check_symbol_exists(daemon unistd.h DAEMON_SYMBOL_EXISTS)
if(DAEMON_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_DAEMON 1 "Define to 1 if you have 'daemon' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_DAEMON TRUE)
else()
    set(HAVE_DAEMON FALSE)
endif()

check_symbol_exists(poll "poll.h" POLL_SYMBOL_EXISTS)
if(POLL_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_POLL 1 "Define to 1 if you have 'poll' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_POLL TRUE)
else()
    set(HAVE_POLL FALSE)
endif()

if(MINGW)
    set(MINGW_BUILD TRUE)
    set(HAVE_GETADDRINFO TRUE)
    set(HAVE_GAI_STRERROR FALSE)
else()
    set(MINGW_BUILD FALSE)
endif()

check_cxx_symbol_exists(timegm "time.h" TIMEGM_SYMBOL_EXISTS)
if(TIMEGM_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_TIMEGM 1 "Define to 1 if you have the 'timegm' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_TIMEGM TRUE)
else()
    set(HAVE_TIMEGM FALSE)
    writeToConfigFile(HAVE_TIMEGM 0 "Define to 1 if you have the 'timegm' function." "${PROJECT_SOURCE_DIR}/src")
endif()

# TODOm: this header cannot be found, yet
check_cxx_symbol_exists(port_associate "port.h" PORT_ASSOCIATE_SYMBOL_EXISTS)
if(PORT_ASSOCIATE_SYMBOL_EXISTS)
    writeToConfigFile(HAVE_PORT_ASSOCIATE 1 "Define to 1 if you have the 'port_associate' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_PORT_ASSOCIATE TRUE)
else()
    writeToConfigFile(HAVE_PORT_ASSOCIATE 0 "Define to 1 if you have the 'port_associate' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_PORT_ASSOCIATE FALSE)
endif()

set(save_CMAKE_LIBRARIES "${CMAKE_REQUIRED_LIBRARIES}")
set(save_CMAKE_INCLUDE_DIRS "${CMAKE_INCLUDE_DIRS}")

pkg_check_modules(KQUEUE "libkqueue")
string(APPEND CMAKE_REQUIRED_LIBRARIES " ${KQUEUE_LIBRARIES}")   # KQUEUE_LIBRARIES evaluates to: kqueue
string(APPEND CMAKE_REQUIRED_INCLUDES " ${KQUEUE_INCLUDE_DIRS}") # KQUEUE_INCLUDE_DIRS evaluates to: /usr/include/kqueue

check_symbol_exists(kqueue "sys/event.h" KQUEUE_SYMBOL_EXISTS)
if(KQUEUE_SYMBOL_EXISTS)
    set(have_kqueue TRUE)
else()
    check_function_exists(kqueue KQUEUE_EXISTS_WITHOUT_DECL)
    if(KQUEUE_EXISTS_WITHOUT_DECL)
        message(WARNING "Function is availabe at kqueue library, but it's declaration is NOT provided into event.h header")
        set(have_kqueue TRUE)
    endif()
endif()

if(have_kqueue)
    writeToConfigFile(HAVE_KQUEUE 1 "Define to 1 if you have the `kqueue' function." "${PROJECT_SOURCE_DIR}/src")
    set(HAVE_KQUEUE TRUE)
    
    set(keventCode [==[
            #include <sys/time.h>
            #include <sys/types.h>
            #include <sys/event.h>

            struct kevent event;

            int main() {
                event.udata = reinterpret_cast<intptr_t>(&event);
                return 0;
            }
        ]==]
    )

    message("Whether struct kevent.udata is intptr_t")
    check_cxx_source_compiles("${keventCode}" KEVENT_CODE_SOURCE_COMPILES)
    if(KEVENT_CODE_SOURCE_COMPILES)
        writeToConfigFile(KEVENT_UDATA_INTPTR_T 1 "Define to 1 if struct kevent.udata is intptr_t." "${PROJECT_SOURCE_DIR}/src")
    else()
        writeToConfigFile(KEVENT_UDATA_INTPTR_T 0 "Define to 1 if struct kevent.udata is intptr_t" "${PROJECT_SOURCE_DIR}/src")
    endif()
else()
	message(WARNING "The kqueue has NOT been found")
    writeToConfigFile(HAVE_KQUEUE 0 "Define to 1 if you have the `kqueue' function." "${PROJECT_SOURCE_DIR}/src")
#    message("Try installing it with the command: sudo apt install libkqueue-dev")
#    message("Possible location where it might be located is: /usr/include/kqueue/sys/event.h")
#    message("and not at the /usr/include. So I have to include the /usr/include/kqueue/ path in")
#    message("in order to find the header  (event.h)")
endif()

set(CMAKE_REQUIRED_LIBRARIES "${save_CMAKE_LIBRARIES}")
set(CMAKE_INCLUDE_DIRS "${save_CMAKE_INCLUDE_DIRS}")

# HINT: this is basically in BSD and macOS operating systems
check_struct_has_member(
    "struct sockaddr_in"
    sin_len
    "sys/types.h; sys/socket.h; netinet/in.h"
    HAVE_SIN_LEN
    LANGUAGE CXX
)

if(HAVE_SIN_LEN)
    writeToConfigFile(HAVE_SOCKADDR_IN_SIN_LEN 1 "Define to 1 if struct sockaddr_in has sin_len member." "${PROJECT_SOURCE_DIR}/src")
else()
    writeToConfigFile(HAVE_SOCKADDR_IN_SIN_LEN 0 "Define to 1 if struct sockaddr_in has sin_len member." "${PROJECT_SOURCE_DIR}/src")
endif()

# HINT: this is basically in BSD and macOS operating systems
check_struct_has_member(
    "struct sockaddr_in6"
    sin6_len
    "sys/types.h; sys/socket.h; netinet/in.h"
    HAVE_SIN6_LEN
    LANGUAGE CXX
)

if(HAVE_SIN6_LEN)
    writeToConfigFile(HAVE_SOCKADDR_IN6_SIN6_LEN 1 "Define to 1 if struct sockaddr_in6 has sin6_len member." "${PROJECT_SOURCE_DIR}/src")
endif()

message("Whether struct option.name is assignable from const char*")
set(nameAssignableFromConst [==[
        #include <unistd.h>
        #include <getopt.h>

        int main() {
            const char* s = "const char";
            option op;
            op.name = s;
            return 0;
        }
    ]==]
)

check_cxx_source_compiles("${nameAssignableFromConst}" OPTION_CONST_NAME_SOURCE_COMPILES)
if(OPTION_CONST_NAME_SOURCE_COMPILES)
    writeToConfigFile(HAVE_OPTION_CONST_NAME 1 "Define 1 if struct option.name is const char*" "${PROJECT_SOURCE_DIR}/src")
endif()

if(websocket)
    writeToConfigFile(ENABLE_WEBSOCKET 1 "Define 1 if WebSocket support is enabled" "${PROJECT_SOURCE_DIR}/src")
    string(APPEND WSLAY_INCLUDE_DIRS "${CMAKE_CURRENT_LIST_DIR}/deps/wslay/lib/includes;${CMAKE_CURRENT_BINARY_DIR}/deps/wslay/lib/includes")
    string(APPEND WSLAY_LIBS "${CMAKE_CURRENT_BINARY_DIR}/deps/wslay/lib/libwslay.so")
    add_subdirectory(deps/wslay)
endif()

if(websocket)
    set(ENABLE_WEBSOCKET TRUE)
else()
    set(ENABLE_WEBSOCKET FALSE)
endif()

if(libaria2)
    set(ENABLE_LIBARIA2 TRUE)
else()
    set(ENABLE_LIBARIA2 FALSE)
endif()

set(srcdir ${CMAKE_CURRENT_SOURCE_DIR})
set(PACKAGE_VERSION ${PROJECT_VERSION})

configure_file(doc/manual-src/en/conf.py.in doc/manual-src/en/conf.py @ONLY)
configure_file(doc/manual-src/pt/conf.py.in doc/manual-src/pt/conf.py @ONLY)
configure_file(doc/manual-src/ru/conf.py.in doc/manual-src/ru/conf.py @ONLY)

if(doc)
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/doc)
endif()

if(ARIA2_STATIC)
    string(APPEND EXTRALDFLAGS " -all-static")
    if(NOT CMAKE_HOST_SYSTEM_NAME STREQUAL MSVC OR NOT CMAKE_HOST_SYSTEM_NAME STREQUAL "Mingw" OR NOT CMAKE_HOST_SYSTEM_NAME STREQUAL "Darwin")
        string(APPEND EXTRALIBS " -lpthread -ldl -lrt")
    endif()
endif()

if(win_build AND libaria2)
    # Creating dll needs this
    string(APPEND EXTRALDFLAGS " -no-undefined")
endif()

set(save_CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS}")
# TODOm: I should check this, with foreach() loop, in the test project I have
if(werror)
    include(CheckCompilerFlag)
    check_compiler_flag(CXX -Wall HAVE_WALL_FLAG)
    check_compiler_flag(CXX -Werror HAVE_WERROR_FLAG)
    check_compiler_flag(CXX -Wformat-security HAVE_FORMAT_SECURITY)

    if(HAVE_WALL_FLAG)
        string(APPEND CMAKE_CXX_FLAGS " -Wall")
    endif()

    if(HAVE_WERROR_FLAG)
        string(APPEND CMAKE_CXX_FLAGS " -Werror")
    endif()

    if(HAVE_FORMAT_SECURITY)
        string(APPEND CMAKE_CXX_FLAGS " -Wformat-security")
    endif()

endif()

string(APPEND WARNCXXFLAGS " ${CMAKE_CXX_FLAGS}")
set(CMAKE_CXX_FLAGS "${save_CMAKE_CXX_FLAGS}")

# Remove possible spaces at the begin - end - and in the middle of the flags
# when assemble the variables into one. This way we avoid compile error: recipe commences before first target. Stop
string(REGEX REPLACE "[ \t\r\n]+" " " CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS}")
string(STRIP "${CMAKE_CXX_FLAGS}" CMAKE_CXX_FLAGS)

add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/src/)

if(buildTests)
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/test/)
endif()

message("")
message(STATUS "Summary of build options\n")

string(APPEND printKeys "\
Build;\
Host;\
Target;\
Install prefix;\
CC;\
CXX;\
CPP;\
CMAKE_CXX_FLAGS;\
CFLAGS;\
CPPFLAGS;\
LDFLAGS;\
LIBS;\
DEFS;\
CXX1XCXXFLAGS;\
EXTRACXXFLAGS;\
EXTRACFLAGS;\
EXTRACPPFLAGS;\
EXTRALDFLAGS;\
WARNCXXFLAGS;\
EXTRALIBS;\
SQLite3;\
LibUV;\
AppleTLS;\
SSL Support;\
GnuTLS;\
WinTLS;\
CA Bundle;\
OpenSSL;\
LibGmp;\
LibNettle;\
LibXML2;\
LibGcrypt;\
LibCares;\
LibExpat;\
Libssh2;\
Zlib;\
Jemalloc;\
Tcmalloc;\
Epoll;\
Bittorrent;\
Metalink;\
XML-RPC;\
Message Digest;\
WebSocket;\
Libaria2;\
Build test directory;\
bash_completion;\
Static Build")

string(APPEND printValues "\
${CMAKE_BUILD_TYPE};\
${CMAKE_HOST_SYSTEM_NAME};\
${CMAKE_SYSTEM_NAME};\
${CMAKE_INSTALL_PREFIX};\
${CC};\
${CXX};\
${CPP};\
${CMAKE_CXX_FLAGS};\
${CFLAGS};\
${CPPFLAGS};\
${LDFLAGS};\
${LIBS};\
${DEFS};\
${CXX1XCXXFLAGS};\
${EXTRACXXFLAGS};\
${EXTRACFLAGS};\
${EXTRACPPFLAGS};\
${EXTRALDFLAGS};\
${WARNCXXFLAGS};\
${EXTRALIBS};\
${have_sqlite3};\
${have_libuv};\
${have_appletls};\
${have_ssl};\
${have_libgnutls};\
${have_wintls} (LIBS=${WINTLS_LIBS});\
${ca_bundle};\
${have_openssl};\
${have_libgmp};\
${have_libnettle};\
${have_libxml2};\
${have_libgcrypt};\
${have_libcares};\
${have_libexpat};\
${have_libssh2};\
${have_zlib};\
${have_jemalloc};\
${have_tcmalloc};\
${have_epoll};\
${bittorrent};\
${metalink};\
${enable_xml_rpc};\
${use_md};\
${websocket};\
${ENABLE_LIBARIA2} (shared = ${BUILD_SHARED_LIBS});\
${buildTests};\
${bashcompletiondir};\
${ARIA2_STATIC}")

# TODOm: currently BUILD_SHARED_LIBS sets to TRUE, but this should change to
# be able to build both shared and static types of library

printBuildOptions(printKeys printValues)

# string(APPEND ...)
# If multiple compiler flags need to be set, they need to be specified as a single string, not as a list.
# CMake will not properly handle flag variables if their contents contain semicolons, which is what a
# list would be turned into if specified by the project


add_custom_target(aria2Help
    COMMAND ${CMAKE_COMMAND} -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/printHelp.cmake"
)