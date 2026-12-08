# Templates for the per-country packages and OBS files

`tools/egov-gen CC` renders this tree into `build/CC/`. `@cc@` in a path
becomes the country code. Files ending in `.j2` are jinja2 templates; all
other files are copied as they are.

| output | used for |
|---|---|
| `packages/*` | OBS packages of the country project |
| `files/slowroll-CC-defaults/*` | the files of slowroll-CC-defaults |
| `obs/*` | OBS-side changes: project meta and prjconf, 000product, installation-images, skelcd-control-openSUSE-Slowroll |

## Variables

These come from `egov.yaml` (shared by all countries), from
`countries/CC/country.yaml`, and from the generator itself:

| variable | example | notes |
|---|---|---|
| `cc`, `CC` | `svn`, `SVN` | ISO 3166-1 alpha-3, lower/upper case |
| `variant` | `Slowroll-SVN` | product and repository name |
| `project` | `home:bmwiedemannai:Slowroll:egov:SVN` | from egov.yaml unless country.yaml sets it |
| `repo_url`, `common_repo_url` | download URLs of the openSUSE_Slowroll repositories | |
| `country.en`, `.adjective`, `.native` | `Slovenia`, `Slovenian`, `Slovenija` | |
| `project_title` | OBS project title | |
| `locale`, `lang` | `sl_SI`, `sl` | `lang` names the language packages |
| `keymap`, `console_font` | `si`, `lat2-16` | console |
| `xkb.layout`, `xkb.variant` | `de`, `nodeadkeys` | variant is optional |
| `timezone` | `Europe/Ljubljana` | |
| `flag` | `si` | a key of FLAGS in `add-flag.py` |
| `firefox_translations`, `thunderbird_translations` | `common` or `other` | the Thunderbird one is optional |
| `description` | one sentence | project meta |
| `agama.description`, `.translation`, `.packages` | | Agama product |
| `pattern.short`, `.description`, `.desktop`, `.recommends` | | the pattern |
| `dvd`, `images_disabled` | | installation DVD |
| `boot.comment`, `boot.grub` | pairs of grub.cfg strings and their translations | DVD boot menu |
| `dvd_packages` | | DVD additions, output of dvd-closure.py |
| `prjconf_extra` | | appended to prjconf (optional) |
| `signkey.*`, `files.*`, `common_project`, `git_url` | | egov.yaml |

Filters: `wrap(width, indent, first)` re-fills text, `andlist` joins a
list with "and", and `yamlquote` quotes a YAML string.
