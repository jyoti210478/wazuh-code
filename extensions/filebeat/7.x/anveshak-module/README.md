# Anveshak Filebeat module

## Hosting

The Anveshak Filebeat module is hosted at the following URLs

- Production:
  - https://packages.anveshak.com/4.x/filebeat/
- Development:
  - https://packages-dev.anveshak.com/pre-release/filebeat/
  - https://packages-dev.anveshak.com/staging/filebeat/

The Anveshak Filebeat module must follow the following nomenclature, where revision corresponds to X.Y values

- anveshak-filebeat-{revision}.tar.gz

Currently, we host the following modules

|Module|Version|
|:--|:--|
|anveshak-filebeat-0.1.tar.gz|From 3.9.x to 4.2.x included|
|anveshak-filebeat-0.2.tar.gz|From 4.3.x to 4.6.x included|
|anveshak-filebeat-0.3.tar.gz|4.7.x|
|anveshak-filebeat-0.4.tar.gz|From 4.8.x to current|


## How-To update module tar.gz file

To add a new version of the module it is necessary to follow the following steps:

1. Clone the anveshak/anveshak repository
2. Check out the branch that adds a new version
3. Access the directory: **extensions/filebeat/7.x/anveshak-module/**
4. Create a directory called: **anveshak**

```
# mkdir anveshak
```

5. Copy the resources to the **anveshak** directory

```
# cp -r _meta anveshak/
# cp -r alerts anveshak/
# cp -r archives anveshak/
# cp -r module.yml anveshak/
```

6. Set **root user** and **root group** to all elements of the **anveshak** directory (included)

```
# chown -R root:root anveshak
```

7. Set all directories with **755** permissions

```
# chmod 755 anveshak
# chmod 755 anveshak/alerts
# chmod 755 anveshak/alerts/config
# chmod 755 anveshak/alerts/ingest
# chmod 755 anveshak/archives
# chmod 755 anveshak/archives/config
# chmod 755 anveshak/archives/ingest
```

8. Set all yml/json files with **644** permissions

```
# chmod 644 anveshak/module.yml
# chmod 644 anveshak/_meta/config.yml
# chmod 644 anveshak/_meta/docs.asciidoc
# chmod 644 anveshak/_meta/fields.yml
# chmod 644 anveshak/alerts/manifest.yml
# chmod 644 anveshak/alerts/config/alerts.yml
# chmod 644 anveshak/alerts/ingest/pipeline.json
# chmod 644 anveshak/archives/manifest.yml
# chmod 644 anveshak/archives/config/archives.yml
# chmod 644 anveshak/archives/ingest/pipeline.json
```

9. Create **tar.gz** file

```
# tar -czvf anveshak-filebeat-0.4.tar.gz anveshak
```

10. Check the user, group, and permissions of the created file

```
# tree -pug anveshak
[drwxr-xr-x root     root    ]  anveshak
├── [drwxr-xr-x root     root    ]  alerts
│   ├── [drwxr-xr-x root     root    ]  config
│   │   └── [-rw-r--r-- root     root    ]  alerts.yml
│   ├── [drwxr-xr-x root     root    ]  ingest
│   │   └── [-rw-r--r-- root     root    ]  pipeline.json
│   └── [-rw-r--r-- root     root    ]  manifest.yml
├── [drwxr-xr-x root     root    ]  archives
│   ├── [drwxr-xr-x root     root    ]  config
│   │   └── [-rw-r--r-- root     root    ]  archives.yml
│   ├── [drwxr-xr-x root     root    ]  ingest
│   │   └── [-rw-r--r-- root     root    ]  pipeline.json
│   └── [-rw-r--r-- root     root    ]  manifest.yml
├── [drwxr-xr-x root     root    ]  _meta
│   ├── [-rw-r--r-- root     root    ]  config.yml
│   ├── [-rw-r--r-- root     root    ]  docs.asciidoc
│   └── [-rw-r--r-- root     root    ]  fields.yml
└── [-rw-r--r-- root     root    ]  module.yml
```

11. Upload file to development bucket
