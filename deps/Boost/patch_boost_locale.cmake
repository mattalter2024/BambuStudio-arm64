# Applied as PATCH_COMMAND for Boost 1.84.0 (idempotent).
#
# CMake 4.5 enforces path-component prefix checks in source_group(TREE ...),
# rejecting include/boost/locale.hpp when the tree root is include/boost/locale.
# Exclude locale.hpp from sources_inc since the next line groups it separately.

set(_locale_cml "libs/locale/CMakeLists.txt")
if(NOT EXISTS "${_locale_cml}")
    message(FATAL_ERROR "[Boost patch] not found: ${_locale_cml}")
endif()

file(READ "${_locale_cml}" _content)
set(_exclude_line "list(FILTER sources_inc EXCLUDE REGEX \"include/boost/locale\\\\.hpp$\")")
string(FIND "${_content}" "${_exclude_line}" _found)
if(NOT _found EQUAL -1)
    message(STATUS "[Boost patch] Boost.Locale source_group already patched")
else()
    set(_old "list(FILTER sources_inc EXCLUDE REGEX \"^src/\")")
    set(_new "${_old}\n${_exclude_line}")
    string(REPLACE "${_old}" "${_new}" _patched "${_content}")
    if(_patched STREQUAL _content)
        message(FATAL_ERROR "[Boost patch] failed to match sources_inc filter in ${_locale_cml}")
    endif()
    file(WRITE "${_locale_cml}" "${_patched}")
    message(STATUS "[Boost patch] patched ${_locale_cml} for CMake 4.5+ source_group(TREE)")
endif()
