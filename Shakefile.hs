{-# LANGUAGE LambdaCase #-}

import Control.Monad (when)
import Data.Maybe (mapMaybe, fromJust)
import Data.List (intercalate)
import System.Console.GetOpt

import Development.Shake
import Development.Shake.FilePath

doc = "book"

newtype Flags
    = OnlyChapters String
    deriving (Show, Eq)

flags :: [OptDescr (Either a Flags)]
flags =
    [ Option ['c'] ["only-chapters"] (ReqArg (Right . OnlyChapters) "PAT")
        "Only include chapters matching 'chap-subchap'."
    ]

sources :: [String]
sources =
    [ "Shakefile.hs"
    , "main.md"
    , "content//"
    , "filters//"
    , "metadata.yaml"
    , "bibliography.bib"
    ]

templatesTypst :: [String]
templatesTypst =
    [ "templates/typst//"
    ]

templatesHtml :: [String]
templatesHtml =
    [ "templates/html//"
    ]

targets :: [String]
targets =
    [ "_build/" <> doc <> ".inc"
    , "_build/" <> doc <> ".md"
    , "_build/" <> doc <> ".native"
    , "_build/" <> doc <> ".typ"
    , "_build/" <> doc <> ".pdf"
    , "_build/" <> doc <> ".html"
    ]

wantAsset :: String -> FilePath
wantAsset = (<>) "copy-"

phonyAsset :: String -> Rules ()
phonyAsset s = phony val $ do
    files <- getDirectoryFiles s ["//*"]
    need [("_build/" <> s) </> f | f <- files]
  where
    val = "copy-" <> s

copyAsset :: String -> Rules ()
copyAsset s = ("_build/" <> s <> "//*") %> \out -> do
    let src = s </> dropDirectory1 (dropDirectory1 out)
    copyFileChanged src out

assetDir :: String -> Rules()
assetDir s = do
    phonyAsset s
    copyAsset s

main :: IO ()
main = shakeArgsWith shOpts flags $ \flags' newTargets -> pure $ Just $ do

    let actualTargets = if null newTargets then targets else newTargets

    want $ actualTargets <>
        [ wantAsset "content"
        , wantAsset "templates"
        , wantAsset "assets"
        ]

    assetDir "content"
    assetDir "templates"
    assetDir "assets"

    phony "clean" $ do
        putInfo "🧹 Cleaning files."
        removeFilesAfter "_build" ["//*"]
        putInfo "✅ Clean complete."

    phony "_sources" $ do
        putInfo "Actual source files:"
        lst <- getDirectoryFiles ""
            $ sources
           <> templatesTypst
           <> templatesHtml
        liftIO $ mapM_ putStrLn lst

    "_build/" <> doc <> ".inc" %> \out -> do
        putInfo "🖋 Handle markdown includes."
        getDirectoryFiles "" sources >>= need
        cmd_ (AddEnv "PANDOC_INCLUDE_NOT_FOUND_ERROR" "1")
            $ "pandoc main.md"
           <> " --lua-filter filters/include-files.lua"
           <> " --from=markdown-auto_identifiers"
           <> " --to=markdown"
           <> " -o " <> out

    "_build/" <> doc <> ".md" %> \out -> do
        putInfo "🖋 Building markdown output."
        let onlyChaptersList = flip mapMaybe flags' $ \case
                OnlyChapters ch -> Just ch
            onlyChaptersString
                = (\s -> "\"" <> s <> "\"")
                $ intercalate "|" onlyChaptersList
            onlyChaptersFilter = case onlyChaptersList of
                [] -> ""
                _ ->
                    " --lua-filter filters/only-chapters.lua"
                    <> " --metadata only-chapters=" <> onlyChaptersString
        when (onlyChaptersList /= []) $ do
            putWarn $ "⥹ Only include chapters: " <> onlyChaptersString

        need ["_build/" <> doc <> ".inc"]
        cmd_ Shell
            $ "pandoc _build/" <> doc <> ".inc"
           <> onlyChaptersFilter
           <> " --lua-filter filters/review.lua"
           <> " --lua-filter filters/login.lua"
           <> " --from=markdown"
           <> " --to=markdown"
           <> " -o " <> out

    "_build/" <> doc <> ".native" %> \out -> do
        putInfo "🖋 Building native output."
        need ["_build/" <> doc <> ".md"]
        cmd_
            $ "pandoc _build/" <> doc <> ".md -o " <> out
           <> " --from markdown"
           <> " --to native"

    "_build/" <> doc <> ".typ" %> \out -> do
        putInfo "🖋 Building typst output."
        gitrev <- fromJust <$> getEnv "GITREV"
        lst <- getDirectoryFiles "" templatesTypst
        need $ lst <> ["_build/" <> doc <> ".md"]
        cmd_
            $ "pandoc _build/" <> doc <> ".md -o " <> out
           <> " --from markdown"
           <> " --to typst"
           <> " --lua-filter filters/pagebreak.lua"
           <> " --lua-filter filters/same-page.lua"
           <> " --lua-filter filters/procedure.lua"
           <> " --lua-filter filters/typst-boxes.lua"
           <> " --lua-filter filters/alphabetical-index.lua"
           <> " --lua-filter filters/xref.lua"
           <> " --abbreviations=assets/abbrevs.txt"
           <> " --metadata-file=metadata.yaml"
           <> " --template=templates/typst/template1-pandoc.typ"
           <> " --metadata gitrev=" <> gitrev

    "_build/" <> doc <> ".pdf" %> \out -> do
        putInfo "🖋 Building pdf output."
        need
            [ "_build/" <> doc <> ".typ"
            , "_build/templates/typst/template2-typst.typ"
            , "_build/templates/typst/style.typ"
            ]
        cmd_ $ "typst compile _build/" <> doc <> ".typ " <> out

    "_build/" <> doc <> ".html" %> \out -> do
        putInfo "🖋 Building html output."
        gitrev <- fromJust <$> getEnv "GITREV"
        lst <- getDirectoryFiles "" templatesHtml
        need $ lst <>
            [ "_build/" <> doc <> ".md"
            , "_build/templates/html/style.css"
            ]
        cmd_
            $ "pandoc _build/" <> doc <> ".md -o " <> out
           <> " --from markdown"
           <> " --to html5"
           <> " --abbreviations=assets/abbrevs.txt"
           <> " --template=templates/html/template.html"
           <> " --css templates/html/style.css"
           <> " --metadata document-css=false"
           <> " --metadata-file=metadata.yaml"
           <> " --include-in-header templates/html/in-header.html"
           <> " --include-before-body templates/html/before-body.html"
           <> " --include-after-body templates/html/after-body.html"
           <> " --lua-filter filters/same-page.lua"
           <> " --lua-filter filters/procedure.lua"
           <> " --lua-filter filters/alphabetical-index.lua"
           <> " --metadata gitrev=" <> gitrev

  where

    shOpts = shakeOptions
        { shakeFiles = "_build"
        , shakeThreads = 4
        , shakeColor = True
        }

