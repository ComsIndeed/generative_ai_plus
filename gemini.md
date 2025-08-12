Check the current directory, and notice the google_generative_package in the .\_references directory for Dart as a dependency in this package. 

I want you to create make this dart package 
- export extensions for serializing and deserializing 
    - parts (that does include data parts), 
    - contents (allow for a wrapper so that other metadata are saved, most importantly generation metadata, grounding metadata, and google search metadata), 
    - and chatsessions (or just chat histories typed List<Content>)
- (notice the shared_preferences package already being installed) create a GenerativeAiManager singleton that allows for storing, persisting, and fetching of saved chat histories
    - Each chat history must have an ID, a label (nullable/optional), and then the content itself
    - Ensure all metadata are saaved and loadable
- create the documentations, list of features, examples with code samples (use "'" for codeblocks instead), and other stuff in the readme.md
- create tests that goes for all possible cases

While writing this package, once you are done with the actual libraries, run the flutter analyzer to check for errors and keep the cycle of fixing then checking until all errors are cleaned up. Then, run the tests and fix the errors that occur.