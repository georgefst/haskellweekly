module HW.Type.App
  ( App,
    getConfig,
    getState,
  )
where

import qualified Control.Monad.IO.Class as IO
import qualified Control.Monad.Trans.Reader as Reader
import qualified Data.IORef as IORef
import qualified HW.Type.Config as Config
import qualified HW.Type.State as State

type App = Reader.ReaderT (IORef.IORef State.State) IO

getConfig :: App Config.Config
getConfig = fmap State.config getState

getState :: App State.State
getState = do
  ref <- Reader.ask
  IO.liftIO $ IORef.readIORef ref
