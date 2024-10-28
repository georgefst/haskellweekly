-- | This module defines a type for capturing all of the runtime state of the
-- Haskell Weekly server.
module HW.Type.State
  ( State (..),
    configToState,
    modifyState,
  )
where

import qualified Data.ByteString as ByteString
import qualified Data.IORef as IORef
import qualified Data.Map as Map
import qualified Data.Text as Text
import qualified Data.Time as Time
import qualified HW.Type.Config as Config
import qualified Network.Wai as Wai

data State = State
  { config :: Config.Config,
    fileCache :: Map.Map FilePath ByteString.ByteString,
    responseCache ::
      Map.Map (Text.Text, Text.Text) (Time.UTCTime, Wai.Response)
  }

-- | Builds up the state using the given config. If anything goes wrong, this
-- will fail.
configToState :: Config.Config -> IO State
configToState config = do
  pure
    State
      { config,
        fileCache = Map.empty,
        responseCache = Map.empty
      }

modifyState :: IORef.IORef State -> (State -> State) -> IO ()
modifyState ref modify =
  IORef.atomicModifyIORef' ref $ \state -> (modify state, ())
