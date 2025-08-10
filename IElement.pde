

abstract class IElements {
  float x, y, w, h;
  boolean hovered = false;
  boolean pressed = false;
  PApplet parent;

  IElements(PApplet par,float x, float y, float w, float h) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.parent = par;
  }

  // Dibuja el elemento
  abstract void draw();

  // Actualiza el estado del elemento, puede ser override
  void set() {
    // Implementación por defecto: no hace nada
  }

  // Verifica si el mouse está sobre el elemento
  void check() {
    hovered = (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h);
  }

  // Eventos del mouse
  void mousePressed() {
    if (hovered) pressed = true;
  }

  void mouseReleased() {
    if (pressed && hovered) set();
    pressed = false;
  }

  void mouseClicked() {
    // Puede extenderse en hijos si se requiere
  }

  // Eventos de teclado
  void keyPressed(char key, int keyCode) {
    // Puede sobreescribirse
  }

  void keyReleased(char key, int keyCode) {
    // Puede sobreescribirse
  }
  
  void mouseWheel(MouseEvent event){  };
}
/////////////////////////////*************************************************************
class Button extends IElements {
  String label;
  int baseColor = color(200);
  int hoverColor = color(220);
  int pressColor = color(150);
  int textColor = color(0);
  PFont font;
  PImage img = null;
  Runnable action;

  // Constructor con texto
  Button(PApplet par,float x, float y, float w, float h, String label, Runnable action) {
    super(par,x, y, w, h);
    this.label = label;
    this.action = action;
    this.font = createFont("Arial", 12);
  }

  // Constructor con imagen
  Button(PApplet par,float x, float y, PImage img, Runnable action) {
    super(par,x, y, img.width, img.height);
    this.img = img;
    this.label = "";
    this.action = action;
  }

  // Constructor con imagen por defecto
  Button(PApplet par,float x, float y, Runnable action) {
    this(par,x, y, loadImage("default.png"), action); // Asegúrate de que "default.png" exista
  }

  void draw() {
    check();
    if (img != null) {
      image(img, x, y);
    } else {
      if (pressed) fill(pressColor);
      else if (hovered) fill(hoverColor);
      else fill(baseColor);

      stroke(0);
      rect(x, y, w, h, 5);

      fill(textColor);
      textAlign(CENTER, CENTER);
      textFont(font);
      text(label, x + w / 2, y + h / 2);
    }
  }

  @Override
  void set() {
    if (action != null) action.run();
  }
} 
/////////////////////////////*************************************************************
class CheckBox extends IElements {
  boolean checked = false;
  String label;
  int boxSize = 20;
  int spacing = 5;
  int textColor = color(0);
  PFont font;
  Runnable action;
  PImage imgOn = null;
  PImage imgOff = null;

  CheckBox(PApplet par,float x, float y, String label, Runnable action) {
    super(par,x, y, 0, 0);
    this.label = label;
    this.action = action;
    this.font = createFont("Arial", 12);
    this.w = boxSize + spacing + textWidth(label);
    this.h = boxSize;
  }

  CheckBox(PApplet par,float x, float y, String label) {
    super(par,x, y, 0, 0);
    this.label = label;
    this.font = createFont("Arial", 12);
    this.w = boxSize + spacing + textWidth(label);
    this.h = boxSize;
  }

  CheckBox(PApplet par,float x, float y, String label, PImage imgOff, PImage imgOn, Runnable action) {
    super(par,x, y, 0, 0);
    this.label = label;
    this.imgOff = imgOff;
    this.imgOn = imgOn;
    this.action = action;
    this.font = createFont("Arial", 12);
    this.w = imgOff.width + spacing + textWidth(label);
    this.h = imgOff.height;
  }

  CheckBox(PApplet par,float x, float y, String label, PImage imgOff, PImage imgOn) {
    super(par,x, y, 0, 0);
    this.label = label;
    this.imgOff = imgOff;
    this.imgOn = imgOn;
    this.font = createFont("Arial", 12);
    this.w = imgOff.width + spacing + textWidth(label);
    this.h = imgOff.height;
  }

  void draw() {
    check();
    if (imgOff != null && imgOn != null) {
      image(checked ? imgOn : imgOff, x, y);
    } else {
      fill(255);
      stroke(0);
      rect(x, y, boxSize, boxSize);
      if (checked) {
        line(x + 4, y + 10, x + 8, y + 14);
        line(x + 8, y + 14, x + 16, y + 6);
      }
    }
    fill(textColor);
    textAlign(LEFT, CENTER);
    textFont(font);
    text(label, x + boxSize + spacing, y + boxSize / 2);
  }

  @Override
  void set() {
    checked = !checked;
    if (action != null) action.run();
  }

  boolean isChecked() {
    return checked;
  }
}
/////////////////////////////*************************************************************
class VarBox extends IElements {
  VarText varText;
  boolean selected = false;
  PFont font;
  PImage bg;
  int type, maxLines, linesN, linesF;
  boolean lock = true;
  float scrollOffset = 0;

  VarBox(PApplet par,float x, float y, int type, boolean lock) {
    this(par,x, y, type, lock, createFont("Arial", 12));
  }

  VarBox(PApplet par,float x, float y, int type, boolean lock, PFont customFont) {
    super(par,x, y, 0, 0);
    this.type = type;
    this.lock = lock;

    this.font = customFont;
    textFont(customFont);

    if (type == 1) bg = loadImage("/text250.png");
    else if (type == 2) bg = loadImage("/int5.png");
    else if (type == 3) bg = loadImage("/yesNo.png");
    else if (type == 4) bg = loadImage("/Phone.png");
    else if (type == 5) bg = loadImage("/text400.png");
    else if (type == 6) bg = loadImage("/2text400.png");
    else if (type == 7) bg = loadImage("/4text400.png");
    else if (type == 8) bg = loadImage("/4text800.png");
    else if (type == 9) bg = loadImage("/date.png");
    else if (type == 10) bg = loadImage("/color.png");

    this.w = bg.width;
    this.h = bg.height;
    this.varText = new VarText(type, w - 10, h, font, lock);
    this.maxLines = varText.maxLines;
    this.linesF = lock ? maxLines : varText.linesFit;
  }

  void draw() {
    check();
    image(bg, x, y);
    fill(0);
    textAlign(LEFT, TOP);
    textFont(font);

    String[] lines = varText.getLines();
    float lineHeight = textAscent() + textDescent();
    float marginY = 5;
    int startLine = int(scrollOffset);
    int endLine = (lines.length > linesF) ? (startLine + linesF) : lines.length;

    for (int i = startLine; i < endLine; i++) {
      if (type == 6 || type == 7 || type == 8) {
        text(lines[i], x + 5, y + marginY + (i - startLine) * lineHeight);
      }
    }

    if (selected && frameCount % 30 < 20) {
      float cursorX = x + 5 + varText.getBarPos();
      float cursorY = y + marginY + (varText.getCursorLine() - startLine) * lineHeight;
      line(cursorX, cursorY, cursorX, cursorY + textAscent());
    }
  }

  @Override
  void set() {
    selected = hovered;
  }

  @Override
  void mouseWheel(MouseEvent event) {
    float e = event.getCount();
    if (linesN > linesF) {
      if (e < 0 && scrollOffset > 0) {
        scrollOffset--;
        varText.arriba();
      } else if (e > 0 && scrollOffset < max(0, linesN - linesF)) {
        scrollOffset++;
      }
    }
  }

  @Override
  void keyPressed(char key, int keyCode) {
    if (!selected) return;

    if (keyCode == BACKSPACE) varText.del();
    else if (keyCode == DELETE) varText.sup();
    else if (keyCode == LEFT) varText.hidari();
    else if (keyCode == RIGHT) varText.tadashi();
    else if (keyCode == UP) varText.arriba();
    else if (keyCode == DOWN) varText.abajo();
    else if (keyCode == ENTER || key == '\n') {
      if (type >= 6 && type <= 8) {
        varText.handleChar('\n');
        linesN = varText.getLines().length;
        if (linesN > linesF) scrollOffset = min(scrollOffset + 1, linesN - linesF);
      } else selected = false;
    } else if (key >= 32 && key <= 126) {
      varText.handleChar(key);
      linesN = varText.getLines().length;
    }
  }
}
/////////////////////////////*************************************************************
class VarText {
  String text = "";
  int index = 0;
  int cursorLine = 0;
  float barPos = 0;
  int maxLines, linesFit;
  float maxWidth;
  PFont font;
  boolean lock;

  VarText(int type, float width, float height, PFont font, boolean lock) {
    this.font = font;
    this.lock = lock;
    textFont(font);
    maxWidth = width;

    float lineHeight = textAscent() + textDescent();
    linesFit = floor((height - 10) / lineHeight);

    if (lock) {
      if (type == 6) maxLines = 2;
      else if (type == 7) maxLines = 4;
      else if (type == 8) maxLines = 3;
      else maxLines = 1;
    } else {
      if (type == 6 || type == 7 || type == 8) maxLines = linesFit * 2;
      else maxLines = 1;
    }
  }

  String[] getLines() {
    return split(text, '\n');
  }

  int getStartOfLineIndex(int lineNum) {
    String[] lines = getLines();
    int sum = 0;
    for (int i = 0; i < lineNum && i < lines.length; i++) {
      sum += lines[i].length() + 1;
    }
    return sum;
  }

  float getBarPos() {
    int lineStart = getStartOfLineIndex(cursorLine);
    return textWidth(text.substring(lineStart, index));
  }

  int getCursorLine() {
    return cursorLine;
  }

  void handleChar(char c) {
    if (c == '\n') {
      String[] lines = getLines();
      if (lines.length >= maxLines) return;
    }
    insert(str(c));
  }

  void insert(String s) {
    text = text.substring(0, index) + s + text.substring(index);
    index += s.length();
    updateCursorLine();
  }

  void updateCursorLine() {
    String[] linesArr = getLines();
    int count = 0;
    for (int i = 0; i < linesArr.length; i++) {
      int lineLen = linesArr[i].length();
      if (index <= count + lineLen) {
        cursorLine = i;
        break;
      }
      count += lineLen + 1;
    }
    int currentLineStart = getStartOfLineIndex(cursorLine);
    barPos = textWidth(text.substring(currentLineStart, index));
  }

  void adjustCursorToScroll(int scroll) {
    if (cursorLine < scroll) {
      cursorLine = scroll;
      index = getStartOfLineIndex(cursorLine);
    }
  }

  void del() {
    if (index > 0) {
      index--;
      text = text.substring(0, index) + text.substring(index + 1);
      updateCursorLine();
    }
  }

  void sup() {
    if (index < text.length()) {
      text = text.substring(0, index) + text.substring(index + 1);
      updateCursorLine();
    }
  }

  void hidari() {
    if (index > 0) {
      index--;
      updateCursorLine();
    }
  }

  void tadashi() {
    if (index < text.length()) {
      index++;
      updateCursorLine();
    }
  }

  void arriba() {
    if (cursorLine > 0) {
      cursorLine--;
      int prevStart = getStartOfLineIndex(cursorLine);
      int nextStart = getStartOfLineIndex(cursorLine + 1);
      int len = nextStart - prevStart - 1;
      index = min(prevStart + (int)(barPos / textWidth(" ")), prevStart + len);
    }
  }

  void abajo() {
    String[] lines = getLines();
    if (cursorLine < lines.length - 1 && cursorLine + 1 < maxLines) {
      cursorLine++;
      int start = getStartOfLineIndex(cursorLine);
      int end = getStartOfLineIndex(cursorLine + 1);
      int len = end - start - 1;
      index = min(start + (int)(barPos / textWidth(" ")), start + len);
    }
  }
}
/////////////////////////////*************************************************************
class DropdownList extends IElements {
  String[] options;
  int selectedIndex = -1;
  boolean expanded = false;
  PFont font;
  float itemHeight = 20;
  int boxWidth;
  int maxVisible = 5;
  int scrollOffset = 0;
  boolean draggingScrollbar = false;
  float dragOffsetY;

  DropdownList(PApplet par,float x, float y, String[] options) {
    super(par,x, y, 100, 20);
    this.options = options;
    this.boxWidth = int(w);
    this.font = createFont("Arial", 12);
  }

  @Override
  void draw() {
    textFont(font);
    stroke(0);

    // Box to toggle dropdown
    fill(255);
    rect(x, y, boxWidth, h);
    textAlign(LEFT, CENTER);

    if (selectedIndex >= 0 && selectedIndex < options.length) {
      fill(0);
      text(options[selectedIndex], x + 5, y + h / 2);
    } else {
      fill(120);
      text("selection", x + 5, y + h / 2);
    }

    if (expanded) {
      int start = scrollOffset;
      int end = min(start + maxVisible, options.length);

      for (int i = start; i < end; i++) {
        float yy = y + h + (i - start) * itemHeight;
        boolean hoverOption = mouseX > x && mouseX < x + boxWidth && mouseY > yy && mouseY < yy + itemHeight;

        if (hoverOption) {
          fill(200);
        } else {
          fill(255);
        }

        stroke(0);
        rect(x, yy, boxWidth, itemHeight);
        fill(0);
        textAlign(LEFT, CENTER);
        text(options[i], x + 5, yy + itemHeight / 2);
      }

      // scrollbar
      if (options.length > maxVisible) {
        float sbHeight = maxVisible * itemHeight;
        float thumbHeight = sbHeight * ((float) maxVisible / options.length);
        float thumbY = y + h + scrollOffset * (sbHeight / options.length);

        fill(180);
        rect(x + boxWidth - 5, y + h, 5, sbHeight);

        fill(100);
        rect(x + boxWidth - 5, thumbY, 5, thumbHeight);

        // scrollbar dragging
        if (draggingScrollbar) {
          float newThumbY = mouseY - dragOffsetY;
          newThumbY = constrain(newThumbY, y + h, y + h + sbHeight - thumbHeight);
          float ratio = (newThumbY - (y + h)) / (sbHeight - thumbHeight);
          scrollOffset = int(ratio * (options.length - maxVisible));
        }
      }
    }
  }

  @Override
  void set() {
    if (!expanded && hovered) {
      expanded = true;
    } else if (expanded) {
      if (options.length > maxVisible) {
        float sbHeight = maxVisible * itemHeight;
        float thumbHeight = sbHeight * ((float) maxVisible / options.length);
        float thumbY = y + h + scrollOffset * (sbHeight / options.length);

        boolean overScrollbar = mouseX > x + boxWidth - 5 && mouseX < x + boxWidth && mouseY > thumbY && mouseY < thumbY + thumbHeight;

        if (overScrollbar) {
          draggingScrollbar = true;
          dragOffsetY = mouseY - thumbY;
          return;
        }
      }

      float mouseYRelative = mouseY - y - h;
      int index = int(mouseYRelative / itemHeight) + scrollOffset;
      if (index >= 0 && index < options.length) {
        selectedIndex = index;
      }
      expanded = false;
      draggingScrollbar = false;
    } else {
      expanded = false;
    }
  }

  @Override
  void mouseReleased() {
    draggingScrollbar = false;
  }

  @Override
  void mouseWheel(MouseEvent event) {
    if (!expanded || options.length <= maxVisible) return;
    float e = event.getCount();
    scrollOffset += int(e);
    scrollOffset = constrain(scrollOffset, 0, options.length - maxVisible);
  }

  String getSelectedOption() {
    return (selectedIndex >= 0 && selectedIndex < options.length) ? options[selectedIndex] : "";
  }

  void setFont(PFont f) {
    font = f;
  }

  void setWidth(int newW) {
    boxWidth = newW;
    this.w = newW;
  }

  void setMaxVisible(int n) {
    maxVisible = n;
  }
} 
//////////////////////////////*********************************
class Slider extends IElements {
  float minVal, maxVal;
  float value;
  boolean dragging = false;
  float sliderHeight = 10;
  float sliderMargin = 5;
  color barColor = color(200);
  color knobColor = color(100);
  String label = "";
  PFont font;

  Slider(PApplet parent, float x, float y, float w, float minVal, float maxVal, float startVal) {
    super(parent, x, y, w, 20);
    this.minVal = minVal;
    this.maxVal = maxVal;
    this.value = constrain(startVal, minVal, maxVal);
    this.font = createFont("Arial", 12);
  }

  void setLabel(String l) {
    label = l;
  }

  float getValue() {
    return value;
  }

  @Override
  void draw() {
    float pos = map(value, minVal, maxVal, x + sliderMargin, x + w - sliderMargin);

    // Draw bar
    stroke(0);
    fill(barColor);
    rect(x, y + h / 2 - sliderHeight / 2, w, sliderHeight);

    // Draw knob
    fill(knobColor);
    ellipse(pos, y + h / 2, 12, 12);

    // Draw label and value
    fill(0);
    textFont(font);
    textAlign(LEFT, BOTTOM);
    text(label, x, y - 3);
    textAlign(RIGHT, BOTTOM);
    text(nf(value, 1, 2), x + w, y - 3);

    if (dragging) {
      value = map(mouseX, x + sliderMargin, x + w - sliderMargin, minVal, maxVal);
      value = constrain(value, minVal, maxVal);
    }
  }

  @Override
  void set() {
    if (hovered) {
      dragging = true;
      updateValueFromMouse();
    }
  }

  @Override
  void mousePressed() {
    super.mousePressed();
    if (hovered) {
      dragging = true;
      updateValueFromMouse();
    }
  }

  @Override
  void mouseReleased() {
    dragging = false;
  }

  void updateValueFromMouse() {
    value = map(mouseX, x + sliderMargin, x + w - sliderMargin, minVal, maxVal);
    value = constrain(value, minVal, maxVal);
  }
}
/////////////////////////////////////////*****************************************************
class ToggleSwitch extends IElements {
  boolean state = false;
  String label = "";
  color onColor = color(0, 200, 100);
  color offColor = color(180);
  color knobColor = color(255);
  float radius;
  PFont font;

  ToggleSwitch(PApplet parent, float x, float y, float w, float h) {
    super(parent, x, y, w, h);
    radius = h * 0.9;
    font = createFont("Arial", 12);
  }

  void setLabel(String l) {
    label = l;
  }

  boolean isOn() {
    return state;
  }

  @Override
  void draw() {
    // Base
    fill(state ? onColor : offColor);
    stroke(0);
    rect(x, y, w, h, h / 2);

    // Knob
    float knobX = state ? x + w - radius/2: x + radius/2;
    fill(knobColor);
    ellipse(knobX, y + h / 2, radius, radius);

    // Label
    fill(0);
    textFont(font);
    textAlign(LEFT, CENTER);
    text(label, x + w + 10, y + h / 2);
    this.check();
  }

  @Override
  void set() {
    state = !state;
  }

  @Override
  void mouseReleased() {
    super.mouseReleased();
  }
}  
//////////////////////////////////////////******************************************
class NumericControl extends IElements {
  int value, minValue, maxValue, step;
  PImage upImg, downImg;
  boolean upHover = false, downHover = false;
  boolean upPressed = false, downPressed = false;
  int lastChangeTime = 0;
  int delay = 300; // primer retardo
  int repeatDelay = 100; // retardo entre repeticiones
  PFont font;

  NumericControl(PApplet parent, float x, float y, float w, float h, int minVal, int maxVal, int step) {
    super(parent, x, y, w, h);
    this.minValue = minVal;
    this.maxValue = maxVal;
    this.step = step;
    this.value = minVal;
    upImg = loadImage("upButton.png");
    downImg = loadImage("downButton.png");
    font = createFont("Arial", 14);
  }

  @Override
  void draw() {
    check();
    // fondo
    fill(240);
    stroke(0);
    rect(x, y, w, h);

    // texto
    fill(0);
    textFont(font);
    textAlign(CENTER, CENTER);
    text(value, x + w / 2, y + h / 2);

    // botones
    image(upImg, x + w, y, h, h / 2);
    image(downImg, x + w, y + h / 2, h, h / 2);

    // lógica de repetición automática
    if (upPressed && upHover && millis() - lastChangeTime > delay) {
      increment();
      lastChangeTime = millis() - (delay - repeatDelay);
      delay = repeatDelay;
    }
    if (downPressed && downHover && millis() - lastChangeTime > delay) {
      decrement();
      lastChangeTime = millis() - (delay - repeatDelay);
      delay = repeatDelay;
    }
  }

  @Override
  void check() {
    super.check();
    upHover = parent.mouseX >= x + w && parent.mouseX <= x + w + h &&
              parent.mouseY >= y && parent.mouseY <= y + h / 2;
    downHover = parent.mouseX >= x + w && parent.mouseX <= x + w + h &&
                parent.mouseY >= y + h / 2 && parent.mouseY <= y + h;
  }

  @Override
  void mousePressed() {
    super.mousePressed();
    if (upHover) {
      increment();
      upPressed = true;
      lastChangeTime = millis();
      delay = 300;
    }
    if (downHover) {
      decrement();
      downPressed = true;
      lastChangeTime = millis();
      delay = 300;
    }
  }

  @Override
  void mouseReleased() {
    super.mouseReleased();
    upPressed = false;
    downPressed = false;
  }

  void increment() {
    if (value + step <= maxValue) value += step;
  }

  void decrement() {
    if (value - step >= minValue) value -= step;
  }

  int getValue() {
    return value;
  }
}
