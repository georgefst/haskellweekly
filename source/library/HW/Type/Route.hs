-- | This module defines a type for all of the routes that the server knows
-- about. By representing the possible routes as a type, it's possible to do
-- type safe routing.
module HW.Type.Route
  ( Route (..),
    toText,
    fromText,
    routeContent,
  )
where

import qualified Data.Text as Text
import qualified HW.Type.BaseUrl as BaseUrl
import qualified HW.Type.Number as Number

data Route
  = SurveyComplete
  | Survey Number.Number
  deriving (Eq, Show)

-- | Renders a route as text.
toTextRelative :: Route -> Text.Text
toTextRelative route = case route of
  Survey number -> "/survey/" <> Number.toText number <> ".html"
  SurveyComplete -> "/survey/complete.html"

-- | Renders a route as text with the given base URL. Redirects are not
-- affected by the base URL, but everything else is.
toText :: BaseUrl.BaseUrl -> Route -> Text.Text
toText baseUrl = mappend (BaseUrl.toText baseUrl) . toTextRelative

-- | Parses a list of strings as a route. Note that some lists of strings go to
-- the same place, so this isn't necessarily a one to one mapping.
fromText :: [Text.Text] -> Maybe Route
fromText path = case path of
  ["survey", "complete.html"] -> Just SurveyComplete
  ["survey", file] -> routeContent "html" Survey file
  _ -> Nothing

-- | Handles routing content by stripping the given extension, parsing what's
-- left of the path, and wrapping the result in a route.
routeContent ::
  Text.Text -> (Number.Number -> Route) -> Text.Text -> Maybe Route
routeContent extension route file =
  case Text.stripSuffix ("." <> extension) file of
    Nothing -> Nothing
    Just text -> case Number.fromText text of
      Left _ -> Nothing
      Right value -> Just $ route value
