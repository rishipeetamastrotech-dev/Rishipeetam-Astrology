// English twin of content/template.mjs: same parts and paragraphs in the same order.
// Mantras and shlokas stay in Telugu letters here; the app re-letters them.
const mandala = [
  ['East', 'Asitanga', 'Brahmi'],
  ['South-east', 'Ruru', 'Maheshwari'],
  ['South', 'Chanda', 'Kaumari'],
  ['South-west', 'Krodha', 'Vaishnavi'],
  ['West', 'Unmatta', 'Varahi'],
  ['North-west', 'Kapala', 'Indrani'],
  ['North', 'Bhishana', 'Chamunda'],
  ['North-east', 'Samhara', 'Mahalakshmi'],
];

export default function build(c, t, b, h) {
  const N = `${t.name} భైరవ`;
  const nama = `ఓం ${N}ాయ నమః`;
  const M = t.moola;
  const who = h.who, dir = h.dir;
  const karaB = ['హ్రాం', 'హ్రీం', 'హ్రూం', 'హ్రైం', 'హ్రౌం', 'హ్రః'];
  const fingers = [
    ['అంగుష్ఠాభ్యాం నమః', 'With the index fingers, stroke the thumbs from base to tip', 'fire'],
    ['తర్జనీభ్యాం నమః', 'With the thumbs, stroke the index fingers', 'air'],
    ['మధ్యమాభ్యాం నమః', 'With the thumbs, stroke the middle fingers', 'space'],
    ['అనామికాభ్యాం నమః', 'With the thumbs, stroke the ring fingers', 'earth'],
    ['కనిష్ఠికాభ్యాం నమః', 'With the thumbs, stroke the little fingers', 'water'],
    ['కరతల కరపృష్ఠాభ్యాం నమః', 'Stroke one palm and then its back with the other palm; change hands and repeat', 'the five elements'],
  ];
  const angas = [
    ['హృదయాయ నమః', 'Touch the heart with the middle three fingers of the right hand', '"Namah" means surrender. My heart is the seat of the Lord.'],
    ['శిరసే స్వాహా', 'Touch the upper front of the head with the middle and ring fingers', `"Svaha" means oblation. I offer into the Lord's fire: ${c.ahuti}`],
    ['శిఖాయై వషట్', 'Close the fist and touch the place of the crown tuft with the thumb', `"Vashat" means radiance. ${c.shikha}`],
    ['కవచాయ హుం', 'Cross the arms, touch both shoulders and stroke downward', `"Hum" is the sound of protection. ${c.kavacha}`],
    ['నేత్రత్రయాయ వౌషట్', 'Touch both eyelids and the point between the eyebrows lightly with the index, middle and ring fingers', `"Vaushat" means light. ${c.netra}`],
    ['అస్త్రాయ ఫట్', 'Circle the right hand around the head, then clap on the left palm with the index and middle fingers', `"Phat" means cutting through. ${c.astra}`],
  ];
  const s = (hd, p) => ({ h: hd, p });
  const same = () => null;

  return [
    s(`${who} — the principle`, c.tattva),
    s('Meditation on the form', [
      ...c.swarupa,
      `Dhyana shloka:\n${b.shloka}\n\nMeaning: ${c.shlokaBhava}`,
      'Do not be disheartened if the form will not stay in the mind at first. See one part with each breath: first the colour, then the face, the hands, the weapons, and last the vehicle. Whatever variant of the form your Guru gives you is your form for meditation.',
    ]),
    s('Who may do this sadhana — the Guru rule', [
      'This sadhana belongs to an initiation-based tradition. Do not begin without the permission and direct guidance of a qualified Guru of that tradition. The description in this app is no substitute for a Guru; it is only to help you understand before you speak to one.',
      'Pregnant women, people who are seriously ill, people under severe mental stress or with sleeplessness, and people with a drinking or drug habit should not begin without advice from a doctor and the Guru. This sadhana does not require harsh fasting or giving up sleep.',
      c.eligibility,
      'The intention must be pure. Do not use this sadhana to harm others or to bring others under your control. Tradition says that for those who do, the sadhana bears no fruit and, what is more, their own mind is spoiled.',
    ]),
    s('Time, place, direction, seat', [
      `Special rule: ${h.vishesha}`,
      c.kala,
      'Length of the sadhana: 41 days. Chant at least 108 times (one mala) every day, which makes 4,428 japa in all. If you wish to do more, ask your Guru. If a day is missed, the Guru decides whether the count must start again.',
      `Direction: the sadhaka faces ${dir}. Seat: a blanket, a mat of kusha grass, or cloth of the colour your Guru names. Padmasana or sukhasana, with the spine straight. If the legs hurt, you may sit in a way that suits your body.`,
      'Place: a clean, quiet puja space at home is enough. A cremation ground, a forest or a lonely place is not needed; this publication does not prescribe them. Sit in the same place at the same time for all 41 days.',
    ]),
    s('Materials', [
      `Special materials for this Bhairava: ${c.samagri}`,
      'General materials: a picture of Bhairava or a lamp, clean water in a copper or brass vessel, a vessel for achamana, incense, akshata (whole rice), sandal paste or vibhuti, sattvic naivedya, a japa mala, a seat.',
      'Once you have chosen a japa mala, keep the same one for all 41 days. Do not give it to anyone else. Keep it in a clean cloth.',
      'This sadhana needs no meat, liquor, blood or sacrifice of any kind. Rishipeetam advises against them.',
    ]),
    s('Opening steps (preliminary sadhana)', [
      'Achamana: sip clean water three times, remembering the names of Keshava.',
      `Sankalpa: "I, (your name), with the permission of my Guru, resolve to do the sadhana of ${who} for 41 days from today, for ${c.sankalpa}." Say the full sankalpa on the first day; on later days one sentence is enough.`,
      'Remembering Ganapati: "ఓం గం గణపతయే నమః" at least 11 times. Remembering the Guru: bow to your Guru in your mind and say "ఓం గురుభ్యో నమః".',
      'Pranayama: seven to eleven slow breaths. Do not hold the breath by force.',
      `Bhuta shuddhi: feel ${c.light} rising from the feet to the head, purifying this body made of the five elements. Feel with confidence that the Lord's protection is all around you.`,
    ]),
    s('Nyasa — introduction and preparation', [
      `"Nyasa" means placing. It is the act of placing the syllables of the mantra in the fingers and limbs, so that the sadhaka's own body is held to be the body of the deity. Its root principle is "devo bhutva devam yajet" — become the god to worship the god. Before the worship of ${who}, nyasa builds the feeling "I am a vessel filled with that radiance".`,
      'Order: achamana, pranayama, sankalpa; kara shuddhi; kara nyasa; anga nyasa; akshara nyasa; vyapaka nyasa; digbandha. Only then dhyana and japa. When the japa is over, do the anga nyasa again and say the digvimoka.',
      'Kara shuddhi: take a little water in both palms and rub the hands as if washing them, saying "ఓం హ్రః అస్త్రాయ ఫట్".',
      'Rishyadi nyasa (rishi, chhandas, devata, bija, shakti, kilaka) is given by the Guru with the mantra at initiation. Say the one given to you after the sankalpa and before the kara nyasa.',
    ]),
    s('Kara nyasa — full text', [
      'Kara nyasa is done with both hands together. Touch the place described while saying each mantra in full.',
      ...fingers.map(([m, how, e], i) => `${i + 1}. ఓం ${karaB[i]} ${N}ాయ ${m}\nHow: ${how}.\nFeeling: the place of ${e}. ${c.kara[i]}`),
    ]),
    s('Anga nyasa — full text', [
      'In anga nyasa the six limbs have six endings: namah, svaha, vashat, hum, vaushat, phat.',
      ...angas.map(([m, how, bh], i) => `${i + 1}. ఓం ${karaB[i]} ${N}ాయ ${m}\nHow: ${how}.\nFeeling: ${bh}`),
    ]),
    s('Akshara nyasa, vyapaka nyasa, digbandha', [
      `The special nyasa of this Bhairava: ${h.nyasa}\n${c.nyasaBhava}`,
      `Vyapaka nyasa: saying "${M}", move both palms from head to feet and from feet to head. Do it three times. Feel that the mantra has spread through the whole body.`,
      'Digbandha: snap the fingers towards each direction, saying:\n' + mandala.map(([d, x]) => `${d} — Om ${x} bhairavaya namah`).join('\n') + '\nAt the end: "bhurbhuvassuvaromiti digbandhah".',
      'Nyasa after the japa: when the japa is complete, do the anga nyasa again and say "bhurbhuvassuvaromiti digvimokah". Do not rise from the seat without releasing what you have bound.',
      `Mudra: ${h.mudra} ${c.mudraBhava}`,
    ]),
    s('Invocation and puja', [
      `Invocation: recite the dhyana shloka, feel that Bhairava has come from the ${dir} and is seated before you, and say "${N}ాయ నమః ఆవాహయామి".`,
      'Shodashopachara — the sixteen services, each with its mantra, how to do it and what to feel:',
      ...[
        ['ధ్యానం సమర్పయామి', 'Join both palms', 'May your form stay in my mind'],
        ['ఆవాహయామి', 'Take akshata in the hand and place it before the Lord', 'Remain here until this puja is complete'],
        ['ఆసనం సమర్పయామి', 'Place a flower as the seat', 'My heart itself is your throne'],
        ['పాద్యం సమర్పయామి', 'Pour water from the spoon near the feet', 'May the wrong paths I have walked be washed away'],
        ['అర్ఘ్యం సమర్పయామి', 'Pour water mixed with akshata and sandal', 'The work of these hands is my offering to you'],
        ['ఆచమనీయం సమర్పయామి', 'Pour a little water three times', 'May my speech become pure'],
        ['స్నానం సమర్పయామి', 'Pour water into a vessel, not on the picture, holding the feeling', 'May my mind be bathed'],
        ['వస్త్రం సమర్పయామి', 'Place a cloth or akshata', 'May my honour stay under your protection'],
        ['యజ్ఞోపవీతం సమర్పయామి', 'Place a sacred thread or akshata', 'May my life become a yajna'],
        ['గంధం సమర్పయామి', 'Apply sandal paste or vibhuti with the ring finger', 'May my conduct be fragrant'],
        ['పుష్పాణి సమర్పయామి', 'One flower with each name of the namavali', 'May my virtues blossom at your feet'],
        ['ధూపం ఆఘ్రాపయామి', 'Show the incense', 'May my cravings rise and pass away like smoke'],
        ['దీపం దర్శయామి', 'Show the lamp to the Lord', 'May my ignorance be dispelled'],
        ['నైవేద్యం నివేదయామి', 'Sprinkle water on the food and show it with the right hand', 'May whatever I eat be your prasada'],
        ['తాంబూలం సమర్పయామి', 'Place betel leaves or fruit', 'May my day end in contentment'],
        ['నీరాజనం, నమస్కారం సమర్పయామి', 'Show the arati, turn once in place as pradakshina, and bow', 'I am yours'],
      ].map(([u, how, bh], i) => `${i + 1}. ${nama} — ${u}\nHow: ${how}.\nFeeling: ${bh}.`),
      `Incense, lamp, naivedya: offer ${c.naivedya}, say "naivedyam samarpayami" and pour a little water. Then betel leaves or fruit, and the arati.`,
      `Worship of the Shakti: remember ${h.shakti}, the Shakti of this Bhairava, say "${t.shaktiMantra}" and offer flowers. ${c.shaktiBhava}`,
      'On a day when time is short, you may do all these services in the mind (manasa puja) and go straight to the japa.',
    ]),
    s('Mantra and japa', [
      `Mantra for daily japa: "${M}". In the 41-day course this is what you chant 108 times every day.`,
      'How to chant: hold the mala in the right hand and move the beads with the thumb and middle finger. The index finger must not touch the mala. Turn back without crossing the meru bead.',
      'Japa is of three kinds: vachika (audible), upamshu (the lips move but others do not hear) and manasika (in the mind only). Upamshu is easiest at the start; manasika with practice; if sleep comes, chant aloud for a while.',
      'Pronounce clearly and slowly. It is best to learn the nasal sound of the bija syllables by hearing it from your Guru. If you make a mistake, stop and say it again properly. The other mantras of this Bhairava are in the "Mantras" tab.',
    ]),
    same(), // daily shlokas: shared with Asitanga
    s('Dhyana shloka, gayatri, names', [
      `Meditation on ${who}:\n${b.shloka}`,
      null, null, null, null, // shared with Asitanga
      `Salutation to the Shakti:\n${t.shaktiMantra}`,
      'Namavali (names for offering flowers):\n' + t.namavali.map((x) => `ఓం ${x} నమః`).join('\n'),
    ]),
    same(), // Kalabhairavashtakam
    same(), // closing shlokas
    s('The course of 41 days', [
      `Days 1 to 11 (foundation): ${c.phases[0]}`,
      `Days 12 to 27 (depth): ${c.phases[1]}`,
      `Days 28 to 41 (steadiness): ${c.phases[2]}`,
      'Record your 108 each day in the japa counter of the app. In the sadhana notes, write how long you sat that day and how it felt. When you read them after 41 days, you will see your progress for yourself.',
    ]),
    s('Daily life, food, rules', [
      'Eat sattvic food during the sadhana. Sleep on time. Do not weaken the body by fasting. Give up liquor, meat and intoxicants. Cut down on lying, anger and speaking ill of others.',
      c.life,
      'A householder should take up strict rules such as brahmacharya only on the Guru\'s advice. Giving up family duties, your job or your medicines for the sake of sadhana is not the aim of this sadhana.',
    ]),
    s('Obstacles, experiences, cautions', [
      'Common obstacles: sleep, a restless mind, aches in the body, lack of time, doubt. The answer is simply to come back to the mantra.',
      'Experiences: some may experience light, a vision of the form, dreams or peace. Some may experience nothing at all; that is not failure. Ask your Guru about experiences.',
      'When to stop: if there is intense fear, sleeplessness, panic, confusion or a health problem, stop the sadhana and see a doctor and your Guru. That is not weakness; it is good sense.',
      `The truth about results: tradition names these fruits for this Bhairava — ${h.aim} But this app promises no result. ${c.notSubstitute}`,
    ]),
    s('Conclusion', [
      'When the sadhana is complete on the 41st day, bow to Bhairava in gratitude. Homa, tarpana and the like exist in the tradition; your Guru decides their measure and method.',
      `Giving: ${c.dana} Give according to your means.`,
      `Ask forgiveness and say the udvasana: "${N}ాయ నమః, యథా స్థానం ప్రతిష్ఠాపయామి". Even after the sadhana is complete, it is good to remember the mantra a little every day. Take your Guru's permission before moving on to another Bhairava sadhana.`,
    ]),
    s('The simple method (for householders)', [
      `For those with little time: bathe, sit facing ${dir}, achamana, a one-sentence sankalpa, remember Ganapati and the Guru, three long breaths, the dhyana shloka once, "${M}" 108 times, and bow. 25 to 30 minutes in all.`,
      'By tradition one may also light a lamp on the Ashtami of every dark fortnight (Kalashtami) and remember this same mantra 108 times.',
      'A small sadhana done regularly and with devotion is better than a big one done once in a while. The Guru\'s permission, health and patience are the three foundations.',
    ]),
    s(`The place of ${who} in the Ashta Bhairava mandala`, [
      'The eight Bhairavas stand with their Shaktis in the eight directions: ' + mandala.map(([d, x, sh]) => `${d}: ${x} (${sh})`).join('; ') + '.',
      ...c.sthana,
      'You can see these directions on the "Ashta Bhairava Mandala" page of the app.',
    ]),
    s('Meaning of the mantra', c.artha),
    s(c.specialTitle, c.special),
    s('Frequently asked questions', [
      ...c.faq,
      'Q: Can women do this sadhana? A: Yes; the rule of the Guru\'s permission is the same for everyone. During menstruation follow your family tradition and your Guru\'s advice; mental japa is accepted in many traditions.',
      'Q: What if I miss a day? A: Do not be afraid. Continue the next day; the Guru decides whether you should start again.',
      'Q: Can I do it without a picture? A: Yes. You can take the lamp itself to be Bhairava.',
      'Q: I said the mantra wrongly. What should I do? A: As soon as you notice, stop and say it properly. Faith and a spirit of asking forgiveness are enough.',
    ]),
    s('Secret sadhana — the inner worship', [
      '"Rahasya" (secret) means the sadhana that no one outside can see, which happens only within the sadhaka. The flowers, lamp and naivedya of outer puja become mind, breath and feeling here. Come to this part only after completing the basic 41-day sadhana and receiving your Guru\'s permission.',
      `First step — the seat in the heart. Sit facing ${dir}; visualise an eight-petalled lotus in the heart and, at its centre, ${c.light}. Stay with this one visualisation, for days or weeks, until the lotus appears steady.`,
      `Second step — installing the Lord. Feel that light slowly gathering into the form of ${who}. First the outline, then the colour, the hands, the weapons, and last the eyes. The moment you feel the eyes open and look at you with compassion, that is the installation.`,
      `Third step — flowers of feeling. ${c.pushpa}`,
      `Fourth step — the weapons. ${c.ayudha} This visualisation must always be turned on the fault within you. Do not bring any person, their face or their name here. The moment you do, it is no longer sadhana.`,
      `Fifth step — japa with the breath. Join the mantra "${M}", without a mala and in the mind, to your natural breathing. The first half as the breath comes in, the second half as it goes out. Do not pull or hold the breath. If you feel dizzy, stop at once and breathe normally.`,
      `Sixth step — the vehicle. ${c.vahana}`,
      'Seventh step — dissolution. Feel the form of Bhairava dissolving back into light, the light into the lotus, the lotus into the heart, the heart into silence. Sit in that silence for a while with one question: "Who is it that sees?"',
      'Closing — coming back to earth. Rub your palms and place them over the eyes, stretch your legs, name three things in the room, drink a little water. Wait at least half an hour before doing things like driving.',
      'Privacy and its limit. By tradition experiences are told to no one but the Guru. But if there is fear, confusion, voices that seem to give you orders, or no sleep for several days, do not keep it secret. Stop the sadhana at once and tell a doctor, your family and your Guru. Anyone who has had a mental illness should not do this part.',
    ]),
    s('Secret sadhana 2 — the eight-petal mandala', [
      `The sadhana of installing the eight Bhairavas with their Shaktis in the eight petals of the heart lotus, with ${who} enthroned at the centre.`,
      'Order of installation — clockwise, one petal at a time:\n' + mandala.map(([d, x, sh]) => `${d} petal — Om ${x} bhairavaya ${sh} sahitaya namah`).join('\n'),
      `With each name, feel a lamp light up in that petal. The lamp in the ${dir} petal burns brighter than the rest, because that is this Lord's own place. When all eight lamps are lit, install the full form of the Lord at the centre and chant "${M}" 108 times in the mind.`,
      `During the japa, feel the light of the eight lamps flowing to the centre and merging into the Lord. ${c.mandalaBhava}`,
      'Close in reverse order: beginning from the north-east and going anticlockwise, each lamp merges into the centre, the eastern lamp last of all. Do not end the sadhana without gathering up what you installed.',
    ]),
    s('Secret sadhana 3 — japa at the chakras', [
      `Japa of the mantra "${M}" resting attention in turn on the places of meditation in the body. There is no locking of the breath and no forcing of energy upward. It is only a practice of moving attention.`,
      ['Muladhara (base of the spine): 9 japa', 'Svadhishthana (below the navel): 9 japa', 'Manipura (navel): 9 japa', 'Anahata (heart): 27 japa', 'Vishuddhi (throat): 27 japa', 'Ajna (between the eyebrows): 27 japa'].map((x, i) => `${x}. Feeling — ${c.chakra[i]}`).join('\n') + '\nTotal 108.',
      c.kendra,
      'At the end bring attention down to the heart, from there to the muladhara, and rest your palms on the ground. If the head feels heavy, hot or under pressure, stop the japa at the upper places and keep attention on the feet.',
    ]),
    s('Secret sadhana 4 — the lamp as witness', [
      `A sadhana done facing ${dir}, before ${c.lamp}. Place the lamp at eye level or a little lower, two or three feet away.`,
      `First say the lamp shloka. Look at the flame softly for a minute; do not stop yourself from blinking. Then close your eyes and see the after-image of the flame between the eyebrows. Chant "${M}" in the mind until that image fades. That is one round. Do seven rounds.`,
      `From the third round, feel that the Lord's face appears in the inner flame. In the fifth round, the weapons; in the seventh, the full form. ${c.deepaBhava}`,
      'Care of the eyes: do not stare at the flame for long without blinking. Anyone with glaucoma, a retinal problem, recent eye surgery or epilepsy should not do this sadhana. Never leave a burning lamp unattended.',
    ]),
    s(`Secret sadhana 5 — ${c.vrata.title}`, c.vrata.p),
    s('Secret sadhana 6 — the special observance of Kalashtami', [
      'The Ashtami of the dark fortnight is Bhairava\'s tithi. You can do this special course on a Kalashtami that falls within the 41 days. The date and the time for your city are on the Kalashtami page of the app.',
      `Morning: the daily sadhana as usual. During the day: sattvic food, little talk, and ${c.kalashtamiSeva}`,
      'At dusk (pradosha): bathe and sit; the full kara nyasa, anga nyasa and digbandha. Then sixteen flowers with the namavali. Then the eight verses of the Kalabhairavashtakam, with its phalashruti.',
      `After that, three malas of "${M}": the first aloud, the second whispered, the third in the mind. The journey of the sound from outside to inside is the secret of the three.`,
      'Closing: gather up the eight-petal mandala, then the shloka offering the japa, the prayer for forgiveness, the shanti mantra and the digvimoka. Share the prasada with your family and give food to one living being.',
    ]),
    s('Secret sadhana 7 — the secret of purashcharana', [
      'Purashcharana is the complete observance done with the mantra placed foremost. The 41-day daily sadhana is getting to know the mantra; purashcharana is living with it. Only the Guru fixes the count, the duration and the time of beginning.',
      'The five limbs of purashcharana:\nJapa — the main count that was fixed.\nHoma — one tenth of the japa count.\nTarpana — one tenth of the homa count.\nMarjana — one tenth of the tarpana count.\nFeeding brahmanas or giving food — one tenth of the marjana count.\nExample: if the japa is 10,000, then homa 1,000, tarpana 100, marjana 10, and food given to one person.',
      'For householders who cannot do homa, there is the custom of extra japa in place of that limb. Do not perform homa in a flat or a closed room.',
      'Five secret rules. One: the same count every day. Two: the seat, the mala and the place do not change. Three: one does not announce that a purashcharana is going on. Four: one does not try to test for results. Five: on the last day the whole fruit is offered at the Guru\'s feet.',
    ]),
    s('Secret sadhana 8 — dissolving into the name', [
      'The last sadhana in this course. A long mantra grows shorter by stages until it merges into silence. It takes about forty minutes in one sitting.',
      `First stage: the full mantra "${M}" 27 times. Attention on the meaning. ${c.laya}`,
      `Second stage: the name mantra "${nama}" 27 times. No asking now. Only a salutation: you are, I am.`,
      `Third stage: the bija alone, "${t.bija}", 27 times, listening to the sound to its very end each time. Not even the name: there is the sound, and the one who hears.`,
      'Fourth stage: "Om" alone, 27 times, each softer than the last. The last Om is completed not on the lips but in the heart.',
      `Fifth stage: nothing. Listen to the listener. If a thought rises, say "${t.bija}" once in the mind. Stay so for ten minutes, then reverse the order: say Om, ${t.bija}, the name and the full mantra once each, offer the japa, and rise.`,
    ]),
  ];
}
