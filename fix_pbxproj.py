import re

pbx_path = '/Users/hint/Desktop/Projects/Develop/Daily & Lives/HabitTracker/HabitTracker.xcodeproj/project.pbxproj'
with open(pbx_path, 'r') as f:
    content = f.read()

missing = {
    'G004': [
        ('LifeTreeNode', 'LifeTreeNode.swift'),
        ('LiquidSelfModels', 'LiquidSelfModels.swift'),
        ('MangaReadingModels', 'MangaReadingModels.swift'),
        ('MovieRecord', 'MovieRecord.swift'),
        ('RelationshipNode', 'RelationshipNode.swift'),
        ('SecretZoneModel', 'SecretZoneModel.swift'),
        ('StudySupportModels', 'StudySupportModels.swift'),
    ],
    'G005': [
        ('KeioSportsClubsView', 'KeioSportsClubsView.swift'),
        ('LifeTreeView', 'LifeTreeView.swift'),
        ('LiquidSelfCheckInSheet', 'LiquidSelfCheckInSheet.swift'),
        ('LiquidSelfContextDetail', 'LiquidSelfContextDetail.swift'),
        ('LiquidSelfContextEditor', 'LiquidSelfContextEditor.swift'),
        ('LiquidSelfContextsEditor', 'LiquidSelfContextsEditor.swift'),
        ('LiquidSelfCoreValuesSheet', 'LiquidSelfCoreValuesSheet.swift'),
        ('LiquidSelfView', 'LiquidSelfView.swift'),
        ('MangaReadingView', 'MangaReadingView.swift'),
        ('MovieDiscoverySheets', 'MovieDiscoverySheets.swift'),
        ('MovieDiscoveryView', 'MovieDiscoveryView.swift'),
        ('RelationshipMapView', 'RelationshipMapView.swift'),
        ('SecretZoneAuthView', 'SecretZoneAuthView.swift'),
        ('SecretZoneView', 'SecretZoneView.swift'),
        ('GmailTodoView', 'SupportFeatures/GmailTodoView.swift'),
        ('SupportFeaturesView', 'SupportFeatures/SupportFeaturesView.swift'),
    ],
    'G008': [
        ('TimetableImporter', 'TimetableImporter.swift'),
    ],
}

idx = 600
for group, files in missing.items():
    for name, path in files:
        a_id = f'A{idx:03d}'
        f_id = f'F{idx:03d}'

        # PBXBuildFile
        build_entry = f"\t\t{a_id} /* {path} in Sources */ = {{isa = PBXBuildFile; fileRef = {f_id} /* {path} */; }};\n"
        content = content.replace('/* End PBXBuildFile section */', build_entry + '/* End PBXBuildFile section */')

        # PBXFileReference
        ref_entry = f"\t\t{f_id} /* {path} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {path}; sourceTree = \"<group>\"; }};\n"
        content = content.replace('/* End PBXFileReference section */', ref_entry + '/* End PBXFileReference section */')

        # PBXGroup children
        group_marker = f"\t\t{group} /* { {'G004':'Models','G005':'Views','G008':'Utils'}[group] } */ = {{"
        # Find the children array end for this group
        pattern = re.compile(rf"(\t\t{group} /\* [^\n]+ /\* = \{{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \([\s\S]*?)(\t\t\t);\n\t\t\tpath")
        def repl(m):
            return m.group(1) + f"\t\t\t\t{f_id} /* {path} */;\n" + m.group(2)
        content = pattern.sub(repl, content)

        # PBXSourcesBuildPhase
        sources_marker = '\t\tS001 /* Sources */ = {\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n'
        sources_end = '\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t};\n/* End PBXSourcesBuildPhase section */'
        sources_entry = f"\t\t\t\t{a_id} /* {path} in Sources */;\n"
        content = content.replace(sources_end, sources_entry + sources_end)

        idx += 1

with open(pbx_path, 'w') as f:
    f.write(content)

print(f'Added {idx - 600} files to project.pbxproj')
