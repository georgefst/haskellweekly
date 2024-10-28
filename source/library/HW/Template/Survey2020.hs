module HW.Template.Survey2020
  ( template,
  )
where

import qualified HW.Template.Base as Base
import qualified Lucid as Html

template :: Html.Html ()
template =
  Base.template "2020 Survey :: Haskell Weekly" mempty $ do
    Html.h2_ [Html.class_ "f2 mv3 tracked-tight"] "2020 Survey"
    Html.p_ $ do
      "Thank you for your submissions! "
      "This survey is now closed. "
      "You can "
      Html.a_
        [ Html.href_
            "https://taylor.fausak.me/2020/11/22/haskell-survey-results/"
        ]
        "view the results"
      "."
