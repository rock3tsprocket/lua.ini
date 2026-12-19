# lua.ini
`lua.ini` is an INI file parser in Lua because... I don't know. There are many
other parsers on the market, I'm not sure why one would choose this one
specifically.

## Supported features
* Reading .INI files
* Sections (no sub-sections though)
* Entire line comments and inline comments

## API
* `read_ini(filename)`: Takes a filename and returns a table containing the
items in the specified .INI file on success, otherwise returns
`fail, <ERROR MESSAGE>, <ERROR CODE>`

Possible errors:
* `"Filename not specified"`, error code `1`
* `"Section identifier at line <LINE> not terminated with ']'"`, error code `2`
* `"No name specified for the key at line <LINE>"`, error code `3`
* `"Value of key 'KEY' has unbalanced quotation marks"`, error code `4`
* `"Key '<KEY>' at line '<LINE>' not defined"`, error code `5`

## Todo
* Add writing support

