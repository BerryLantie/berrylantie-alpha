# **Core Concept**

survival &amp; social gathering kolaborasi Luanti dan Heartopia

setiap pemain harus memiliki tujuan pribadi/*self* *objective* seperti daily quest

dan *collaborative* *objective* misalnya *event*

tambahkan elemen survival sebagai *self* *objective* seperti pada Luanti, misalnya mencari makanan untuk tetap hidup

## Masalah dan Solusi

- **Batasan Jumlah Pemain**

			pada Heartopia, jumlah pemain maksimal dalam satu server hanya 12<br>			ini bukan karena batasan performa, tapi karena desain dunia yang prebuild<br>			dan hanya menyediakan 12 slot wilayah pada tempat tertentu untuk pemain

			masalah ini tidak ada pada Luanti, karena dunianya *voxel based*<br>			sehingga setiap wilayah dapat dimodifikasi dan dimiliki oleh pemain

- **Sistem Ekonomi**

			pada Heartopia, pemain disulitkan dengan pilihan mata uang yang terlalu banyak<br>			ada Kristal Moonlight, Kristal Hati, Bintang Harapan, Mata Uang Event \(memiliki batas waktu\)<br>			dan Koin\.

			pada Luanti bahkan tidak ada sistem mata uang, karena setiap pemain dapat saling<br>			berbagi item apapun yang dimilikinya\. namun tidak ada item spesial seperti item yang harus<br>			dibeli, misalnya koleksi edisi terbatas di Heartopia\.

- **Alat Utama**

			pada Luanti, alat merupakan item yang dapat dibuat sendiri dan memiliki *durability*<br>			ketika durability alat telah habis, maka alat akan hancur dan pemain harus menggantinya<br>			terdapat banyak alat dengan kegunaannya masing\-masing, namun yang paling sering<br>			digunakan hanyalah sedikit\.

			pada Heartopia pemain memiliki alat secara default, alat adalah bagian dari pemain yang<br>			tidak dapat hilang\. ketika *durability* alat telah habis, pemain dapat memulihkannya<br>			menggunakan *item tool repair*\.

- **Kemampuan Membangun Dunia**

			pada Luanti, dunia berbasis *voxel cube* 1x1 meter, sehingga pemain bisa bebas membuat<br>			apapun menggunakan blok\. namun fitur ini tidak begitu presisi dalam hal skala,<br>			misalnya pintu 2x1 meter terasa sangat pendek, atau lebar tembok minimal 1x1 meter<br>			terasa tidak logis\. selain itu bagian natural seperti *terrain* lebih sulit didaki karena <br>			*block based*\.  inilah alasan mengapa game seperti ini tidak dapat memiliki kendaraan\.

			pada Heartopia, bangunan dibentuk pada *grid* dengan skala presisi yang telah diatur<br>			misalnya untuk tembok hanya dapat dipasang pada *grid* dengan *margin* 0,8 meter<br>			atau jendela dan pintu dapat dipasang pada *grid* dengan *margin* 0,5 meter<br>			ini mencegah pemain membuat bentuk bangunan yang tak logis dan membuat<br>			tiap bangunan terlihat natural\. selain itu terrain menggunakan *vertex mesh*, <br>			sehingga terlihat lebih natural dan dapat dengan mudah didaki\.

- **Tujuan \(*Objective*\)**
    - ***Self* *Objective***
        - **Luanti**
            - **Bertahan hidup dengan membuat rumah dan melawan mob**
            - **Menambang material langka \(logam, emas, berlian\)**
            - **Mengalahkan Boss \(*ender dragon*\)**
        - **Heartopia**
            - **Tugas Harian \(Daily Quest\)**
            - **Tugas Event** **\(Event Quest\)**
            - **Memancing**
            - **Berkebun**
            - **Menangkap Serangga**
            - **Memotret Burung**
    - ***Collaborative* *Objective***
        - **Luanti**
            - **Membangun Dunia**
            - **Bertualang**
            - **Bertukar Item \(barter\)**
            - **Mengalahkan Boss \(*ender dragon*\)**
        - **Heartopia**
            - **Membangun Rumah**
            - **Pesta**
            - **Acara Kompetitif**
                - **Membangun Bersama**
                - **Petak Umpet**
                - **Parkour**

## Interaksi Sosial:

- **Pertemanan**:
    - pemain yang saling berteman tidak dapat menyerang satu sama lain
    - pertemanan memungkinkan untuk menggunakan emote kolaborasi sepearti bergandengan tangan atau berpelukan
- **Percakapan**:
    - bisa dua mode, percakapan publik, dan percakapan *bubble*
    - *default* menggunakan percakapan *bubble* \(seperti heartopia\)
    - email, yaitu pesan yang dikirim khusus ke pemain yang saling berteman
- **Emote**:
    - emote individu
    - emote kolaborasi

## Mekanika Dasar:

- **Gerakan**:
    - berjalan
    - berlari
    - melompat
    - emote
- **Sudut Pandangan**

			menggunakan tampilan *thirdperson* bisa juga switch ke mode *firstperson*

			secara *default* menggunakan tampilan *thirdperson*

- **Alat \(*Tools*\)**
    - \-
- **Sumber Daya \(*Items*\)**
    - \-
- **Dunia \(*level design*\)**:
    - bertipe *open\-world*
    - area dan vegetasi dihasilkan otomatis \(*procedurally generated terrain*\)
    - setiap wilayah dapat diubah secara bebas ataupun dimiliki oleh pemain tertentu, seperti sistem protected area pada Luanti
    - \-

## Core Loop:

- **Tujuan \(*goals/objective*\)**
    - ***Self* *Objective***
        - \-
    - ***Collaborative* *Objective***
        - \-
- **Tantangan \(*challenge*\)**

		  \-

- **Hadiah \(*reward*/*enhancment*/*items*\)**

		 \-

