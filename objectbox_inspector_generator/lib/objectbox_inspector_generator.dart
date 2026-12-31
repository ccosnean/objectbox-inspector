library objectbox_inspector_generator;

import 'package:build/build.dart';

import 'package:objectbox_inspector_generator/src/code_builder.dart';
import 'package:objectbox_inspector_generator/src/entity_parser.dart';

/// The output file name for the generated code in the directory of your project.
const outputFile = 'lib/objectbox.inspector.g.dart';

/// A builder that finds and describes the ObjectBox entities of each library.
///
/// This builder scans the codebase for classes annotated with @Entity and describes
/// their properties and relations in intermediate files in the build cache.
Builder parseEntitiesAndGenerateItsCode(BuilderOptions options) =>
    EntityParser();

/// A builder that merges the parsed entity code and produces the final output file.
Builder mergeCodeAndProduceOutput(BuilderOptions options) => CodeBuilder();
