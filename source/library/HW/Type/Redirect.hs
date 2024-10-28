-- | This module defines a type for handling HTTP redirects.
module HW.Type.Redirect
  ( Redirect,
    toRoute,
    fromRoute,
    fromText,
  )
where

import qualified Data.Text as Text
import qualified HW.Type.Route as Route

newtype Redirect
  = Redirect Route.Route
  deriving (Eq, Show)

-- | Converts a redirect into a route so that it can be used somewhere like an
-- HTTP header.
toRoute :: Redirect -> Route.Route
toRoute (Redirect route) = route

-- | Converts a route into a redirect.
fromRoute :: Route.Route -> Redirect
fromRoute = Redirect

-- | Handles routing all redirect routes.
fromText :: [Text.Text] -> Maybe Redirect
fromText path = fmap Redirect $ case path of
  ["surveys", file] -> Route.routeContent "html" Route.Survey file
  _ -> Nothing
