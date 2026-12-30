---
layout: page
title: Ask Game Control
body_class: faq
---
{%- assign start = site.hunt.start_time | strip -%}
{%- assign where = site.hunt.location_name | strip -%}
{%- assign map = site.hunt.location_map_url | strip -%}

## What is Get A Clue?

Get A Clue is an all-day puzzle hunt across metro Atlanta, held every spring since 1989. Teams drive between locations, solving clues and completing challenges.

## When is it?

Get A Clue {{ site.hunt.year }} is on **{% include hunt-date.html %}**. {% if start == "TBD" or start == "" %}The start time will be posted here.{% else %}The game starts at {{ start }}.{% endif %} Plan on a full day.

## Where does it start?

{% if where == "TBD" or where == "" %}The starting location will be posted here.{% else %}The opening clue is at **{{ where }}**{% if map != "" %} ([map]({{ map }})){% endif %}.{% endif %} The clues lead to locations across the city.

## How much does it cost to play?

Registration is {{ site.registration.fee }}. A team can have as many players as can legally ride in one vehicle. {{ site.registration.discount }}

## What if I don’t have a team?

[Email Game Control](mailto:{{ site.contact.email }}) and we’ll put you in touch with other players looking for a team.

## What vehicles are allowed?

Any vehicle that is legal to drive and has a seatbelt for every player.

## What are the clues like?

The clues take logic, creativity, and quick thinking. If you need help, ask a parent for the [GAC Manual](/manual/).

## What if we get stuck?

Every clue has hints, Game Control runs a help line during the hunt, and you can skip any clue.

## How do you win?

The first team to finish all the clues, after bonuses, wins. The winning team is added to [the History Books](/history/) and runs the next year’s Get A Clue.

## GAC Parents: registration and rules {#parents}

Register your team on [the Register page](/register/). Obey all traffic laws and Game Control’s instructions. Every player must sign a waiver before playing.

## Who is Game Control? {#game-control}

[Game Control](/contact/) is made possible by Viewers Like You. Thank You!
