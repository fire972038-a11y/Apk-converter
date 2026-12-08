extends Reference
# ============================================================================
#  STORY TEXT  --  saari kahani / dialogue yahin hai. Sirf text badlo, code nahi.
#  Har line:  ["Naam", "text"]     naam khaali "" ho to narration (bina naam ke).
#  Naam ke portraits: scripts/dialog.gd -> PORTRAITS (Riya, Fire, Chhota Fire, Kou)
#  Chalane ka tareeka:  yield(Dialog.run(ST.DIARY), "completed")
# ============================================================================

# ---------------------------------------------------------------- RAAT (room.gd)
const NIGHT_INTRO = [
    ["", "Raat ke 12:40. Kamre mein bas ghadi ki tik-tik hai."],
    ["Riya", "Neend nahi aa rahi... aaj bhi."],
    ["Riya", "Sabke paas koi na koi hota hai. Kisi ka haath, kisi ka intezaar. Mere paas bas ye khaali kamra hai."],
    ["", "(Chalo: Arrow keys ya WASD, daudne ke liye Shift.  Kisi cheez ke paas jaake E ya Space dabao.)"],
]

const DIARY = [
    ["", "Diary ka aakhri page. Likhawat thodi kaanp rahi hai."],
    ["Riya", "'Aaj phir socha: wo kab milega jo mujhe bina bataye samajh jaye? Mera soulmate...'"],
    ["Riya", "Kitna intezaar... aur kitni baar khud ko samjhaya ki bas thoda aur."],
]

const CLOCK = [
    ["", "Alarm subah 6 baje ka set hai."],
    ["Riya", "Kal phir wahi din. Wahi raasta. Bas ek cheez badalti nahi: ye khaali sa lagna."],
]

const PHOTOS = [
    ["", "Shelf par dost ki ek photo: dono haath pakde hue, aur dono ke chehre par wahi muskaan."],
    ["Riya", "Kitne khush lagte hain... Mujhe bhi kabhi aisa koi milega?"],
    ["Riya", "Shayad wo kahin hai. Shayad abhi door."],
]

const GUITAR = [
    ["", "Purani guitar. Kabhi ek gaana likha tha, 'kisi' ke liye. Us 'kisi' ka naam ab tak khaali hai."],
    ["", "Tum ek taar chhedti ho. Kamre mein ek halki si awaaz tairti hai."],
    ["Riya", "Ek taar ab bhi dhun mein hai."],
]

const BAG = [
    ["Riya", "School bag. Kal event ki list bhi leke jaani hai... aur chehre par muskaan bhi."],
]

const BED = [
    ["Riya", "Bistar... par neend aaj nahi aayegi."],
]
const BED_HINT = [
    ["", "(Shayad pehle kamre ko ek baar achhe se dekh lo.)"],
]

const WINDOW_FIRST = [
    ["", "Bahar poora chaand hai. Aasmaan mein bas kuch hi taare."],
    ["Riya", "Itni badi raat, aur main akeli jaagi hui."],
]

const FLAME_APPEARS = [
    ["", "Khidki ke paas halki si laal-narangi roshni jhilmila rahi hai."],
    ["Riya", "Yeh... kya hai?"],
]

const WINDOW_FLAME = [
    ["", "Tum khidki ke paas jaati ho. Roshni tez hoti jaati hai... aur tez... aur tez..."],
]

const DOOR_NIGHT = [
    ["Riya", "Itni raat ko bahar? Nahi. Subah dekhte hain."],
]

# ---------------------------------------------------------------- FIRE KI ENTRY
const FIRE_TALK = [
    ["Fire", "Arre! Itni der se koi itni zor se 'kaash' soch raha tha. Sunke aana hi pada."],
    ["Riya", "Tum... kaun ho? Aur ye roshni... tum sach mein ho?"],
    ["Fire", "Main Fire. Wishon ke peeche-peeche chalta hoon. Aur tumhari wish ki awaaz is kamre mein sabse tez thi."],
    ["Riya", "Maine toh kuch maanga hi nahi."],
    ["Fire", "Maangna sirf zubaan se nahi hota. Tumne har raat ek hi cheez maangi hai: koi jo tumse sach mein pyaar kare."],
    ["Riya", "..."],
    ["Fire", "Main tumhein ek wish dunga. Bolo, tumhein kahan jaana hai? Kis duniya mein?"],
]

const WISH_OPTIONS = [
    "Mujhe Ao Haru Ride ki duniya mein jaana hai!",
    "Mujhe wahan jaana hai jahan koi mera intezaar kare... Ao Haru Ride ki duniya.",
]

const AFTER_WISH = [
    ["Fire", "Ao Haru Ride... theek hai. Wo duniya ek wish se bhi zyada khoobsurat hai."],
    ["Fire", "Par ek baat suno. Us duniya mein jaate hi tum us anime ke baare mein thoda bahut bhool jaogi."],
    ["Riya", "Bhool jaungi?!"],
    ["Fire", "Excitement ke liye. Agar tumhein sab pata hoga, to kahani mein surprise kahan bachega?"],
    ["Fire", "Daro mat. Kuch yaadein yaad bhi rahengi. Dhundhli, par sach."],
    ["Riya", "...Theek hai. Main taiyaar hoon."],
    ["Fire", "Achha. Aankhein band karo."],
    ["", "Fire ne chutki bajayi."],
]

# ---------------------------------------------------------------- SUBAH (room_morning.gd)
const ALARM = [
    ["", "Subah ke 6 baje. Alarm ki awaaz poore kamre mein goonj rahi hai."],
]

const WAKE = [
    ["Riya", "Uff... itna ajeeb sapna. Ek ladka, jiske sar par aag ka mukut tha... ek wish... Ao Haru Ride..."],
    ["Riya", "Haha. Bas sapna tha. Kitna real lag raha tha."],
]

const MINI_FIRE_1 = [
    ["Chhota Fire", "Sapna nahi hai! Jaldi taiyaar ho jao!"],
    ["Riya", "K-kaun?! Tum... wahi Fire ho? Itne chhote?!"],
    ["Chhota Fire", "Is duniya mein main thoda chhota hoon, aur cute bhi. Par kaam wahi: bhool gayi? Tum event representative ho!"],
]

const MINI_FIRE_2 = [
    ["Riya", "Ye sach mein ho raha hai?!"],
    ["Chhota Fire", "Haan, sach mein! Pehle kapde badlo. Almira wahan hai. Phir darwaze se bahar."],
]

const WARDROBE_OPEN = [
    ["", "Tumne almira khol di. Andar ek outfit tumhara intezaar kar raha hai."],
]

const WARDROBE_CHANGED = [
    ["Riya", "Wah... jacket, bag, towel... ye outfit toh bilkul mere liye bana hai!"],
    ["Chhota Fire", "Perfect! Ab chalo. Raaste mein ek ghar padega. Wahin se aaj ka din shuru hota hai."],
]

const WARDROBE_DONE = [
    ["Riya", "Almira ab khaali hai. Chalo, der ho rahi hai."],
]

const DOOR_LOCKED = [
    ["Riya", "Pajama mein bahar? Pehle almira se kapde badalne chahiye."],
]

const DOOR_OPEN = [
    ["", "Tum darwaza kholkar bahar nikalti ho."],
]

# ---------------------------------------------------------------- RAASTA (street.gd)
const STREET_INTRO = [
    ["", "Ghar ke bahar. Subah ki thandi hawa mein sakura ki khushboo ghuli hai."],
    ["Riya", "Ye raasta... pehle kabhi nahi dekha. Phir bhi kuch dhundhla sa jaana-pehchana lagta hai."],
    ["Chhota Fire", "Seedha chalte jao. Wo ghar sadak ke mod par hai. Dhyan se dekhna: wahin se shuru hota hai sab."],
]

const STREET_LAMP = [
    ["Riya", "Street lamp abhi tak jal rahi hai. Subah itni jaldi bhi ho sakti hai?"],
    ["Chhota Fire", "Kahani mein roshni tab tak rukti hai, jab tak zaroorat ho."],
]

const STREET_TREE = [
    ["", "Sakura ka bada ped. Pankhudiyan halki hawa mein ghoomti hui neeche aa rahi hain."],
    ["Riya", "Is ped ke neeche kuch hua tha... Shayad ek wada? Yaad nahi aa raha."],
]

const STREET_BIKE = [
    ["", "Ek purani cycle ped ke paas khadi hai."],
    ["Riya", "Cycle... chhatri... baarish. Ye teeno kisi yaad ke tukde hain. Poori kahani ab bhi dhundhli hai."],
]

const STREET_SIGN = [
    ["", "Gate ke paas ek naam-patti: 'KOU HOUSE / MABUCHI'."],
    ["Riya", "Kou... Mabuchi... Mujhe ye naam kyun yaad hai? Dhundhli yaad: baarish, ek chhatri, ek ladka jo kam bolta tha."],
]

const STREET_GATE = [
    ["Riya", "...Yehi hai. Kou ka ghar."],
    ["Chhota Fire", "Ruk jao. Dil ki dhadkan sunna. Ab kuch hone wala hai."],
]

# ---------------------------------------------------------------- KOU KA GHAR (anime.gd)
const ANIME_ARRIVE = [
    ["", "Subah ka halka andhera. Sakura ki pankhudiyan hawa mein jaise ruk si gayi hain."],
    ["Riya", "(Kou ka ghar... dil zor se dhadak raha hai.)"],
    ["Chhota Fire", "Lohe ka gate band hai. Halka sa dhakka do. Phir seedha darwaze tak jao aur ghanti bajao."],
]

const GATE_OPEN = [
    ["", "Tum lohe ke gate ko halke se dhakelti ho... Gate 'chiiirrr' ki awaaz ke saath dheere-dheere khulta hai."],
    ["Riya", "Khul gaya... Ab seedha darwaze tak."],
]
const GATE_HINT = "Gate ke andar chalo. Darwaze ke paas jaake E dabao: ghanti"

const BELL = [
    ["", "Tum ghanti ke button par ungli rakhti ho... Ting-tong!"],
    ["Riya", "(Itni dhadkan kyun? Bas ek ghanti hi toh bajayi hai.)"],
]

const KOU_OPENS = [
    ["", "Andar se kadmon ki awaaz. Phir darwaza khulta hai."],
    ["", "Aur darwaze par khada hai Kou... bina shirt ke. Kandhe par bas ek towel."],
]

const KOU_TALK_1 = [
    ["Riya", "K-K-K-Kou?! Ye... ye kya hai?! Tum abhi tak nange khade ho?!"],
    ["Kou", "...Nange? Abhi nahakar nikla tha. Itni subah kaun aata hai?"],
    ["Riya", "Hume training centre jana hai! Late ho jayenge, aur tum... tum shirt tak nahi pehne ho!"],
    ["Kou", "Training centre... aaj? ...Hmm. Haan, yaad aaya."],
]

const KOU_GRAB = [
    ["", "Kou ne ek second socha. Phir bina kuch kahe tumhara haath pakad liya."],
]

const KOU_TALK_2 = [
    ["Kou", "Chal, andar. Do minute lagenge. Bahar khade khade tum bhi kuch nahi kar paogi."],
    ["Riya", "A-arre! Haath... haath chhodo! Main andar nahi aa- Kou!!"],
]

const KOU_END = [
    ["Chhota Fire", "(muskurate hue) Aur ye raha pehla 'oh no'. Chalo, andar ka ghar bhi dekhte hain."],
]
const ANIME_TITLE = "~ Ek Nayi Shuruaat ~"

# ---------------------------------------------------------------- SCHOOL (school.gd)
const SCHOOL_INTRO = [
    ["", "Kou ke saath tum school pahunchti ho. Gate par festival ke banners lage hain, par sab kuch abhi thoda dhundhla sa hai."],
    ["Riya", "Yeh toh mera school hai... event ki taiyari mein itna sannata kyun?"],
    ["Chhota Fire", "Yahan sab kuch tumhari wish se bana hai. Ghoom lo, dekh lo."],
    ["Chhota Fire", "Wo notice board dekho. Aur us cycle ko bhi."],
]

# ---------------------------------------------------------------- KOU KA GHAR, ANDAR (house.gd)
const HOUSE_ARRIVE = [
    ["", "Kou tumhara haath pakde hue ghar ke andar le aata hai. Genkan mein jooton ki halki si khat-khat."],
    ["Riya", "Ye kya kar rahe ho?! Haath chhodo! Kisi ne dekh liya toh?!"],
    ["Kou", "Bahar khade rahenge toh bahar ke logon ko disturb hoga. Main nahakar aata hoon."],
    ["Riya", "N-nahakar?! Abhi?! Hume late ho rahe hain!"],
    ["Kou", "Do minute. Tab tak ghar dekh lo. Kuch toot-futne wali cheez mat chhuna."],
    ["", "Kou ne haath chhoda aur gali ki taraf chala gaya. Thodi der mein paani girne ki awaaz aane lagi."],
]

const HOUSE_ALONE = [
    ["Riya", "...Sach mein chhod gaya. Kitna ajeeb hai sab."],
    ["Chhota Fire", "Ghar ghoom lo, Riya. Har cheez ki apni ek kahani hoti hai."],
    ["", "(Chalo: Arrow keys / WASD, daudo: Shift.  Cheezon ke paas E dabao.)"],
]

const HOUSE_KITCHEN = [
    ["", "Kitchen ka sink aur dish rack: do plate, do cup. Sab kuch bilkul saaf."],
    ["Riya", "Ek insaan ke hisaab se kuch zyada hi saaf-suthra."],
]
const HOUSE_FRIDGE = [
    ["", "Fridge par ek sticky note: 'Doodh khatam. Kal laana.' Likhawat Kou ki lagti hai."],
    ["Riya", "Itna practical! Bilkul uske jaisa."],
]
const HOUSE_ISLAND = [
    ["", "Rice cooker aur microwave. Rice cooker ka dhakkan thoda tedha rakha hai."],
    ["Riya", "Roz isi mein akele khana banata hoga..."],
]
const HOUSE_TABLE = [
    ["", "Chaar kursiyan, par table par bas ek hi jagah ka saaman rakha hai."],
    ["Riya", "Chaar kursiyan aur ek hi insaan. Yahan itni khamoshi kyun hai?"],
]
const HOUSE_TATAMI = [
    ["", "Tatami ka kamra. Band TV, saaf-suthre sliding doors, aur khidki se aati halki roshni."],
    ["Riya", "Yahan bahut shanti hai. Ajeeb si, par achhi lagti hai."],
]
const HOUSE_STAIRS = [
    ["", "Seedhiyon ki lakdi ki patti mein chhoti-chhoti roshni jal rahi hai."],
    ["Riya", "Upar shayad uska kamra hoga. Nahi... ye sab chhoona theek nahi."],
]
const HOUSE_DOOR_WAIT = [
    ["Riya", "Kou ko bina bataye nikal jaun? Nahi, thoda intezaar karte hain."],
]

const HOUSE_PILLAR = [
    ["", "Kitchen aur tatami ke beech ek lakdi ka khamba. Us par pencil ke nishaan: 2021, 2022, 2023... aur sabse neeche likha hai 'Kou'."],
    ["Riya", "Ye... height ke nishaan? Har saal ek line."],
    ["Riya", "(Mujhe yaad hai... koi tha jo yahin khada hoke apni lambai naapta tha. Dhundhli si yaad.)"],
    ["", "Tum ungli se 2023 ki line chhuti ho. Tabhi peeche se kadmon ki awaaz aati hai."],
]

const HOUSE_HINT = [
    ["Chhota Fire", "Wo kitchen ke paas, tatami ke raaste par lakdi ka khamba dekho. Us par kuch likha hai."],
]

const KOU_BACK = [
    ["", "Kou nahakar waapas aata hai. Ab usne jacket pehni hui hai, aur kandhe par bag."],
    ["Kou", "...Tum yahan khadi kya kar rahi ho? Ye khamba?"],
    ["Riya", "Ye tumhari height ke nishaan hain na? 2021, 2022, 2023... aur ye 'Kou'."],
    ["Kou", "(thoda sharmate hue) Bachpan ki aadat hai. Har saal ek nishaan. Bas, ab ghoorna band karo."],
    ["Riya", "Aur ab tum theek se kapde bhi pehne ho. Chalo, training centre ke liye der ho rahi hai!"],
    ["Kou", "Haan, haan. Chal."],
]

const HOUSE_EXIT = [
    ["", "Dono jooton ko pehenkar darwaze se bahar nikal jaate hain."],
]
