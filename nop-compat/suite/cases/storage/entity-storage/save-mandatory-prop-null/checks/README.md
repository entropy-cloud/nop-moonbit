# storage:entity-storage#save-mandatory-prop-null

- `profile.excludePointers`: `/body/msg` embeds the server-generated entity id of the failed save attempt ("用户:<generated-id>..."), so it is excluded on both sides; the error code and parameter structure stay pinned by assertions.
