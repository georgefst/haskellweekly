-- | This module defines the application that the server, uh, serves.
-- Applications take in requests and give out responses.
module HW.Application
  ( application,
  )
where

import qualified Control.Monad.Trans.Reader as Reader
import qualified Data.IORef as IORef
import qualified Data.Text as Text
import qualified Data.Text.Encoding as Text
import qualified Data.Text.Encoding.Error as Text
import qualified HW.Handler.Common as Common
import qualified HW.Handler.Redirect as Redirect
import qualified HW.Handler.Survey as Survey
import qualified HW.Handler.SurveyComplete as SurveyComplete
import qualified HW.S3 as S3
import qualified HW.Type.App as App
import qualified HW.Type.Number as Number
import qualified HW.Type.Redirect as Redirect
import qualified HW.Type.Route as Route
import qualified HW.Type.State as State
import qualified Network.Wai as Wai

-- | The whole application. From a high level, this is responsible for checking
-- the request method and path. If those route to an appropriate handler, this
-- calls that handler and returns the response.
application :: IORef.IORef State.State -> Wai.Application
application ref request respond =
  case (requestMethod request, requestRoute request) of
    ("GET", Just routeOrRedirect) -> do
      response <- Reader.runReaderT (handle routeOrRedirect) ref
      respond response
    ("POST", Just (Right (Route.Survey year))) | Number.toNatural year == 2022 -> do
      body <- Wai.strictRequestBody request
      S3.upload body
      response <- Reader.runReaderT (Redirect.handler $ Redirect.fromRoute Route.SurveyComplete) ref
      respond response
    _ -> respond Common.notFound

-- | Gets the request method as a string. This is convenient because request
-- methods are technically byte strings, but almost always they can be thought
-- of as plain ASCII strings.
requestMethod :: Wai.Request -> Text.Text
requestMethod = Text.decodeUtf8With Text.lenientDecode . Wai.requestMethod

-- | Gets the route out of the request. If the request's path doesn't match
-- any known routes, returns 'Nothing'.
requestRoute :: Wai.Request -> Maybe (Either Redirect.Redirect Route.Route)
requestRoute request =
  let path = Wai.pathInfo request
   in case Route.fromText path of
        Just route -> Just $ Right route
        Nothing -> Left <$> Redirect.fromText path

-- | Handles a particular route by calling the appropriate handler and
-- returning the response.
handle ::
  Either Redirect.Redirect Route.Route ->
  App.App Wai.Response
handle routeOrRedirect = case routeOrRedirect of
  Left redirect -> Redirect.handler redirect
  Right route -> case route of
    Route.Survey number -> Survey.handler number
    Route.SurveyComplete -> SurveyComplete.handler
