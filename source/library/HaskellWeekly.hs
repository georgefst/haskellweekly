-- | This module defines the public Haskell Weekly API. Since Haskell Weekly
-- isn't actually published on Hackage, the exposed API is deliberately
-- minimal. For local development with GHCi, all modules are available anyway.
module HaskellWeekly
  ( Main.defaultMain,
    Package.getDataDir,
  )
where

import qualified HW.Main as Main
import qualified Paths_haskellweekly as Package
